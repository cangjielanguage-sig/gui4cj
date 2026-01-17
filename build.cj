/**
 * gui4cj 构建脚本
 * 
 * 此脚本在 cjpm build 时自动执行，负责编译 native C 库
 * 并将编译好的动态库放入仓颉产物目录
 * 
 * 特性：
 *   - 当被其他项目依赖时，自动把 native 库复制到调用者的 target 目录
 *   - 用户只需源码引用 gui4cj，无需单独编译
 * 
 * 使用方法：cjpm build
 * 
 * 支持的钩子：
 *   - pre-build: 构建前执行（编译 native 库）
 *   - post-build: 构建后执行（验证产物）
 *   - pre-clean: 清理前执行
 */

import std.process.*
import std.fs.*
import std.io.*
import std.env.*

// 全局配置（从 cjpm.toml 和命令行参数获取）
var g_targetDir: String = "target"      // 默认值，会从 cjpm.toml 读取
var g_buildType: String = "release"     // 默认值，会从命令行参数读取
var g_packageName: String = "gui4cj"    // 默认值，会从 cjpm.toml 读取

// 获取环境变量（通过 shell）
func getEnvVar(name: String): ?String {
    let proc = launch("sh", ["-c", "echo \$${name}"], stdOut: ProcessRedirect.Pipe)
    let reader = StringReader<InputStream>(proc.stdOutPipe)
    let output = reader.readToEnd()
    proc.wait()
    let value = output.trimAscii()
    if (value.isEmpty()) {
        return None
    }
    return Some(value)
}

// 从 cjpm.toml 读取配置
func loadCjpmConfig(projectDir: String): Unit {
    let tomlPath = "${projectDir}/cjpm.toml"
    if (!exists(Path(tomlPath))) {
        return
    }
    
    // 使用 grep 提取配置值
    // 读取 target-dir
    let targetDirProc = launch("sh", ["-c", "grep -E '^\\s*target-dir\\s*=' '${tomlPath}' | head -1 | sed 's/.*=\\s*\"\\([^\"]*\\)\".*/\\1/'"],
        stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Pipe)
    let targetDirReader = StringReader<InputStream>(targetDirProc.stdOutPipe)
    let targetDirOutput = targetDirReader.readToEnd().trimAscii()
    targetDirProc.wait()
    if (!targetDirOutput.isEmpty()) {
        g_targetDir = targetDirOutput
    }
    
    // 读取 package name
    let nameProc = launch("sh", ["-c", "grep -E '^\\s*name\\s*=' '${tomlPath}' | head -1 | sed 's/.*=\\s*\"\\([^\"]*\\)\".*/\\1/'"],
        stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Pipe)
    let nameReader = StringReader<InputStream>(nameProc.stdOutPipe)
    let nameOutput = nameReader.readToEnd().trimAscii()
    nameProc.wait()
    if (!nameOutput.isEmpty()) {
        g_packageName = nameOutput
    }
}

// 从命令行参数解析构建类型
func parseBuildType(): Unit {
    // 检查 cjpm 命令行是否包含 --debug 或 -g 参数
    // 方法1: 检查环境变量
    match (getEnvVar("CJPM_BUILD_TYPE")) {
        case Some(buildType) =>
            if (buildType == "debug") {
                g_buildType = "debug"
            }
            return
        case None => ()
    }
    
    // 方法2: 检查父进程 cjpm 的命令行参数
    let proc = launch("cat", ["/proc/self/stat"], stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Pipe)
    let reader = StringReader<InputStream>(proc.stdOutPipe)
    let statContent = reader.readToEnd()
    proc.wait()
    
    var currentPid: Int64 = 0
    let endParen = statContent.lastIndexOf(")")
    match (endParen) {
        case Some(end) =>
            let rest = statContent[(end + 1)..].trimAscii()
            let parts = rest.split(" ")
            if (parts.size > 1) {
                let ppidStr = parts[1].trimAscii()
                for (b in ppidStr.toArray()) {
                    if (b >= 48 && b <= 57) {
                        currentPid = currentPid * 10 + Int64(b - 48)
                    }
                }
            }
        case None => ()
    }
    
    // 向上查找 cjpm 进程并读取其命令行
    for (_ in 0..20) {
        let (ppid, name) = getProcessInfo(currentPid)
        if (ppid == 0 || name.isEmpty()) {
            break
        }
        
        if (name.contains("cjpm")) {
            // 读取 cjpm 的命令行参数
            let cmdlineProc = launch("cat", ["/proc/${currentPid}/cmdline"],
                stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Pipe)
            let cmdlineReader = StringReader<InputStream>(cmdlineProc.stdOutPipe)
            let cmdline = cmdlineReader.readToEnd()
            cmdlineProc.wait()
            
            // 检查是否包含 debug 相关参数
            if (cmdline.contains("--debug") || cmdline.contains("-g") || cmdline.contains("debug")) {
                g_buildType = "debug"
            }
            break
        }
        
        if (ppid == currentPid || ppid <= 1) {
            break
        }
        currentPid = ppid
    }
}

// 获取 gui4cj 项目的根目录（通过查找 cjpm.toml）
func getGui4cjRoot(): String {
    // 方法1: 尝试从当前目录向上查找 gui4cj
    var searchPath = "."
    for (_ in 0..10) {
        let tomlPath = "${searchPath}/cjpm.toml"
        if (exists(Path(tomlPath))) {
            // 检查是否是 gui4cj 项目
            let nativePath = "${searchPath}/native/gui4cj_native.c"
            if (exists(Path(nativePath))) {
                // 获取绝对路径
                let proc = launch("realpath", [searchPath], stdOut: ProcessRedirect.Pipe)
                let reader = StringReader<InputStream>(proc.stdOutPipe)
                let output = reader.readToEnd()
                proc.wait()
                return output.trimAscii()
            }
        }
        searchPath = "${searchPath}/.."
    }
    
    // 方法2: 尝试从环境变量
    match (getEnvVar("GUI4CJ_ROOT")) {
        case Some(root) => return root
        case None => ()
    }
    
    // 默认返回当前目录
    return "."
}

// 获取进程的工作目录 (Linux)
func getProcessCwd(pid: Int64): ?String {
    let cwdLink = "/proc/${pid}/cwd"
    let proc = launch("readlink", ["-f", cwdLink], stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Pipe)
    let reader = StringReader<InputStream>(proc.stdOutPipe)
    let output = reader.readToEnd()
    let exitCode = proc.wait()
    if (exitCode == 0) {
        let cwd = output.trimAscii()
        if (!cwd.isEmpty()) {
            return Some(cwd)
        }
    }
    return None
}

// 获取进程的父进程 ID 和进程名 (Linux)
func getProcessInfo(pid: Int64): (Int64, String) {
    let statPath = "/proc/${pid}/stat"
    let proc = launch("cat", [statPath], stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Pipe)
    let reader = StringReader<InputStream>(proc.stdOutPipe)
    let content = reader.readToEnd()
    proc.wait()
    
    // 格式: pid (name) state ppid ...
    // 找到 name 的位置（在括号内）
    let startParen = content.indexOf("(")
    let endParen = content.lastIndexOf(")")
    
    match ((startParen, endParen)) {
        case (Some(start), Some(end)) =>
            let name = content[(start + 1)..end]
            let rest = content[(end + 1)..].trimAscii()
            let parts = rest.split(" ")
            if (parts.size > 1) {
                // parts[0] 是 state, parts[1] 是 ppid
                let ppidStr = parts[1].trimAscii()
                var ppid: Int64 = 0
                for (b in ppidStr.toArray()) {
                    if (b >= 48 && b <= 57) {  // '0' = 48, '9' = 57
                        ppid = ppid * 10 + Int64(b - 48)
                    }
                }
                return (ppid, name)
            }
        case _ => ()
    }
    return (0, "")
}

// 获取调用者项目目录
// 通过向上遍历父进程，找到 cjpm 进程，获取其工作目录
func getCallerProjectDir(): String {
    let gui4cjRoot = getGui4cjRoot()
    
    // 获取当前进程 PID（通过读取 /proc/self/stat）
    let proc = launch("cat", ["/proc/self/stat"], stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Pipe)
    let reader = StringReader<InputStream>(proc.stdOutPipe)
    let statContent = reader.readToEnd()
    proc.wait()
    
    // 从 stat 中解析当前进程的 PPID（父进程 ID）
    // 格式: pid (name) state ppid ...
    var currentPid: Int64 = 0
    let endParen = statContent.lastIndexOf(")")
    match (endParen) {
        case Some(end) =>
            let rest = statContent[(end + 1)..].trimAscii()
            let parts = rest.split(" ")
            if (parts.size > 1) {
                // parts[0] 是 state, parts[1] 是 ppid - 这是 cat 的 ppid，即 build-script
                let ppidStr = parts[1].trimAscii()
                for (b in ppidStr.toArray()) {
                    if (b >= 48 && b <= 57) {
                        currentPid = currentPid * 10 + Int64(b - 48)
                    }
                }
            }
        case None => ()
    }
    
    if (currentPid == 0) {
        return gui4cjRoot
    }
    
    // 向上遍历父进程，查找 cjpm
    for (_ in 0..20) {
        let (ppid, name) = getProcessInfo(currentPid)
        
        if (ppid == 0 || name.isEmpty()) {
            break
        }
        
        // 检查是否是 cjpm 进程
        if (name.contains("cjpm")) {
            // 找到 cjpm，获取其工作目录
            match (getProcessCwd(currentPid)) {
                case Some(cwd) =>
                    // 验证是有效的项目目录
                    if (exists(Path("${cwd}/cjpm.toml"))) {
                        return cwd
                    }
                case None => ()
            }
        }
        
        // 防止死循环
        if (ppid == currentPid || ppid <= 1) {
            break
        }
        currentPid = ppid
    }
    
    // 回退到 gui4cjRoot
    return gui4cjRoot
}

// 检测操作系统
func detectOS(): String {
    let proc = launch("uname", ["-s"], stdOut: ProcessRedirect.Pipe)
    let reader = StringReader<InputStream>(proc.stdOutPipe)
    let output = reader.readToEnd()
    proc.wait()
    
    let result = output.trimAscii()
    if (result.contains("Linux")) {
        return "linux"
    } else if (result.contains("Darwin")) {
        return "macos"
    } else if (result.contains("MINGW") || result.contains("MSYS") || result.contains("CYGWIN")) {
        return "windows"
    }
    
    return "linux"
}

// 检测 CPU 架构
func detectArch(): String {
    let proc = launch("uname", ["-m"], stdOut: ProcessRedirect.Pipe)
    let reader = StringReader<InputStream>(proc.stdOutPipe)
    let output = reader.readToEnd()
    proc.wait()
    
    let result = output.trimAscii()
    if (result == "x86_64" || result == "amd64") {
        return "x86_64"
    } else if (result == "aarch64" || result == "arm64") {
        return "aarch64"
    }
    
    return "x86_64"
}

// 获取产物目录名
func getTargetDirName(os: String, arch: String): String {
    let osName = match (os) {
        case "linux" => "linux"
        case "macos" => "darwin"
        case "windows" => "windows"
        case _ => "linux"
    }
    return "${osName}_${arch}_llvm"
}

// 获取 native 库名称
func getNativeLibName(os: String): String {
    match (os) {
        case "linux" => "libgui4cj_native.so"
        case "macos" => "libgui4cj_native.dylib"
        case "windows" => "gui4cj_native.dll"
        case _ => "libgui4cj_native.so"
    }
}

// 检查文件是否存在
func fileExists(path: String): Bool {
    return exists(Path(path))
}

// 在指定目录执行 native 构建脚本
func runNativeBuild(os: String, gui4cjRoot: String): Int64 {
    println("=== gui4cj Native 库构建 ===")
    println("操作系统: ${os}")
    println("gui4cj 路径: ${gui4cjRoot}")
    
    var exitCode: Int64 = 0
    
    match (os) {
        case "linux" =>
            let scriptPath = "${gui4cjRoot}/scripts/build_linux.sh"
            println("执行: bash ${scriptPath}")
            let proc = launch("bash", [scriptPath], 
                workingDirectory: Path(gui4cjRoot),
                stdOut: ProcessRedirect.Inherit,
                stdErr: ProcessRedirect.Inherit)
            exitCode = proc.wait()
            
        case "macos" =>
            let scriptPath = "${gui4cjRoot}/scripts/build_macos.sh"
            println("执行: bash ${scriptPath}")
            let proc = launch("bash", [scriptPath], 
                workingDirectory: Path(gui4cjRoot),
                stdOut: ProcessRedirect.Inherit,
                stdErr: ProcessRedirect.Inherit)
            exitCode = proc.wait()
            
        case "windows" =>
            let scriptPath = "${gui4cjRoot}/scripts/build_windows.ps1"
            println("执行: powershell ${scriptPath}")
            let proc = launch("powershell", 
                ["-ExecutionPolicy", "Bypass", "-File", scriptPath],
                workingDirectory: Path(gui4cjRoot),
                stdOut: ProcessRedirect.Inherit,
                stdErr: ProcessRedirect.Inherit)
            exitCode = proc.wait()
            
        case _ =>
            println("错误: 不支持的操作系统 ${os}")
            exitCode = 1
    }
    
    return exitCode
}

// 复制文件
func copyFile(src: String, dst: String): Bool {
    let proc = launch("cp", ["-f", src, dst],
        stdOut: ProcessRedirect.Inherit,
        stdErr: ProcessRedirect.Inherit)
    return proc.wait() == 0
}

// 创建目录
func mkdirp(dir: String): Bool {
    let proc = launch("mkdir", ["-p", dir],
        stdOut: ProcessRedirect.Inherit,
        stdErr: ProcessRedirect.Inherit)
    return proc.wait() == 0
}

// pre-build 钩子：编译 native 库
func stagePreBuild(): Int64 {
    println("")
    println("========================================")
    println("  gui4cj - Pre-Build: 编译 Native 库")
    println("========================================")
    println("")
    
    let os = detectOS()
    let arch = detectArch()
    let gui4cjRoot = getGui4cjRoot()
    let callerDir = getCallerProjectDir()
    
    // 加载配置
    loadCjpmConfig(gui4cjRoot)
    parseBuildType()
    
    println("检测到环境:")
    println("  操作系统: ${os}")
    println("  CPU 架构: ${arch}")
    println("  gui4cj 路径: ${gui4cjRoot}")
    println("  调用者路径: ${callerDir}")
    println("  目标目录: ${g_targetDir}")
    println("  构建类型: ${g_buildType}")
    println("  包名: ${g_packageName}")
    println("")
    
    let platformDir = getTargetDirName(os, arch)
    let libName = getNativeLibName(os)
    
    // native 库在 gui4cj 目录下的位置
    let nativeLibInGui4cj = "${gui4cjRoot}/${g_targetDir}/${platformDir}/${g_buildType}/bin/${libName}"
    
    // 检查 native 库是否已存在
    var needBuild = true
    if (fileExists(nativeLibInGui4cj)) {
        println("✓ Native 库已存在: ${nativeLibInGui4cj}")
        needBuild = false
    }
    
    // 如果需要构建
    if (needBuild) {
        let exitCode = runNativeBuild(os, gui4cjRoot)
        
        if (exitCode != 0) {
            println("")
            println("错误: Native 库构建失败 (exit code: ${exitCode})")
            return exitCode
        }
        
        // 验证构建结果
        if (!fileExists(nativeLibInGui4cj)) {
            println("✗ Native 库未生成: ${nativeLibInGui4cj}")
            return 1
        }
        println("✓ Native 库构建成功: ${nativeLibInGui4cj}")
    }
    
    // ========== 复制 native 库到各个目标目录 ==========
    
    // 1. 复制到 gui4cj 自身的 target/<buildType>/gui4cj 目录
    let gui4cjReleaseDir = "${gui4cjRoot}/${g_targetDir}/${g_buildType}/${g_packageName}"
    mkdirp(gui4cjReleaseDir)
    copyFile(nativeLibInGui4cj, "${gui4cjReleaseDir}/${libName}")
    println("✓ 复制到: ${gui4cjReleaseDir}/${libName}")
    
    // 2. 复制到 gui4cj 的 unittest_bin 目录
    let gui4cjTestDir = "${gui4cjRoot}/${g_targetDir}/${g_buildType}/unittest_bin"
    mkdirp(gui4cjTestDir)
    copyFile(nativeLibInGui4cj, "${gui4cjTestDir}/${libName}")
    
    // 3. 如果是被其他项目依赖调用，复制到调用者的 target 目录
    if (callerDir != gui4cjRoot) {
        println("")
        println("检测到被其他项目依赖，复制 native 库到调用者目录...")
        
        // 加载调用者的配置
        var callerTargetDir = "target"
        let callerTomlPath = "${callerDir}/cjpm.toml"
        if (exists(Path(callerTomlPath))) {
            let proc = launch("sh", ["-c", "grep -E '^\\s*target-dir\\s*=' '${callerTomlPath}' | head -1 | sed 's/.*=\\s*\"\\([^\"]*\\)\".*/\\1/'"],
                stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Pipe)
            let reader = StringReader<InputStream>(proc.stdOutPipe)
            let output = reader.readToEnd().trimAscii()
            proc.wait()
            if (!output.isEmpty()) {
                callerTargetDir = output
            }
        }
        
        // 复制到调用者的 target/<buildType>/gui4cj 目录
        let callerReleaseDir = "${callerDir}/${callerTargetDir}/${g_buildType}/${g_packageName}"
        mkdirp(callerReleaseDir)
        if (copyFile(nativeLibInGui4cj, "${callerReleaseDir}/${libName}")) {
            println("✓ 复制到: ${callerReleaseDir}/${libName}")
        }
        
        // 也复制到调用者的 target/<platform>/<buildType>/bin 目录
        let callerBinDir = "${callerDir}/${callerTargetDir}/${platformDir}/${g_buildType}/bin"
        mkdirp(callerBinDir)
        copyFile(nativeLibInGui4cj, "${callerBinDir}/${libName}")
    }
    
    println("")
    println("Pre-Build 完成")
    return 0
}

// 使用 find 命令查找缺少 native 库的依赖目录
func findAndCopyNativeLib(gui4cjRoot: String, libName: String): Unit {
    // 源 native 库位置
    let srcLib = "${gui4cjRoot}/${g_targetDir}/${g_buildType}/${g_packageName}/${libName}"
    if (!fileExists(srcLib)) {
        println("⚠ 源 native 库不存在: ${srcLib}")
        return
    }
    
    // 使用 find 命令查找所有包含 libgui4cj.so 但没有 libgui4cj_native.so 的目录
    // 搜索范围是 gui4cj 的父目录（通常是用户项目的父目录）
    let searchRoot = "${gui4cjRoot}/.."
    
    // 搜索模式使用 g_buildType 和 g_packageName
    let searchPattern = "*/${g_targetDir}/${g_buildType}/${g_packageName}/*"
    let proc = launch("find", [searchRoot, "-name", "libgui4cj.so", "-path", searchPattern, "-type", "f"],
        stdOut: ProcessRedirect.Pipe,
        stdErr: ProcessRedirect.Pipe)
    let reader = StringReader<InputStream>(proc.stdOutPipe)
    let output = reader.readToEnd()
    proc.wait()
    
    let lines = output.split("\n")
    for (line in lines) {
        let path = line.trimAscii()
        if (path.isEmpty()) {
            continue
        }
        
        // 获取目录路径
        let lastSlashOpt = path.lastIndexOf("/")
        var dir = ""
        match (lastSlashOpt) {
            case Some(idx) => dir = path[0..idx]
            case None => continue
        }
        
        // 跳过 gui4cj 自己的目录
        if (dir.contains("${gui4cjRoot}/${g_targetDir}")) {
            continue
        }
        
        // 检查该目录是否缺少 native 库
        let targetNativeLib = "${dir}/${libName}"
        if (!fileExists(targetNativeLib)) {
            println("复制 native 库到: ${dir}/")
            copyFile(srcLib, targetNativeLib)
        }
    }
}

// post-build 钩子：验证构建产物并复制 native 库到依赖项目
func stagePostBuild(): Int64 {
    println("")
    println("========================================")
    println("  gui4cj - Post-Build: 验证产物")
    println("========================================")
    println("")
    
    let os = detectOS()
    let arch = detectArch()
    let gui4cjRoot = getGui4cjRoot()
    
    // 加载配置
    loadCjpmConfig(gui4cjRoot)
    parseBuildType()
    
    let platformDir = getTargetDirName(os, arch)
    let libName = getNativeLibName(os)
    
    var success = true
    
    // 检查 gui4cj 目录的产物
    let nativeLib = "${gui4cjRoot}/${g_targetDir}/${platformDir}/${g_buildType}/bin/${libName}"
    let releaseLib = "${gui4cjRoot}/${g_targetDir}/${g_buildType}/${g_packageName}/${libName}"
    
    if (fileExists(nativeLib)) {
        println("✓ Native 库: ${nativeLib}")
    } else if (fileExists(releaseLib)) {
        println("✓ Native 库: ${releaseLib}")
    } else {
        println("✗ Native 库未找到")
        success = false
    }
    
    // 查找并复制 native 库到所有依赖了 gui4cj 的项目
    println("")
    println("查找依赖 gui4cj 的项目...")
    findAndCopyNativeLib(gui4cjRoot, libName)
    
    println("")
    if (success) {
        println("Post-Build 完成")
    } else {
        println("Post-Build 有警告")
    }
    
    return 0
}

// pre-clean 钩子
func stagePreClean(): Int64 {
    println("")
    println("========================================")
    println("  gui4cj - Pre-Clean: 清理 Native 构建")
    println("========================================")
    println("")
    
    let gui4cjRoot = getGui4cjRoot()
    loadCjpmConfig(gui4cjRoot)
    
    let buildDir = "${gui4cjRoot}/native/build"
    
    println("清理 native 构建目录: ${buildDir}")
    let proc = launch("rm", ["-rf", buildDir],
        stdOut: ProcessRedirect.Inherit,
        stdErr: ProcessRedirect.Inherit)
    proc.wait()
    println("✓ 清理完成")
    
    return 0
}

// 主入口
main(): Int64 {
    let argv = getCommandLine()
    
    if (argv.size < 2) {
        return 0
    }
    
    let command = argv[1]
    
    match (command) {
        case "pre-build" => stagePreBuild()
        case "post-build" => stagePostBuild()
        case "pre-clean" => stagePreClean()
        case _ => 0
    }
}
