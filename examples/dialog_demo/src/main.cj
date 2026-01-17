/**
 * gui4cj Dialog 示例
 * 使用 gui4cj 提供的 Dialog 组件
 */

package dialog_demo

import gui4cj.*

main(): Int64 {
    let app = App()
    let window = app.newWindow("Dialog Demo")
    window.resize(Size(400.0, 300.0))
    
    // 创建确认对话框，使用 gui4cj 的 Dialog
    let dialog = Dialog("Login", "Do you want to login?", DialogType.Confirmation)
    
    // 清除默认按钮，添加自定义按钮
    dialog.clearButtons()
    dialog.addButton("ok", DialogResult.Confirm)
    dialog.addButton("Cancel", DialogResult.Cancel)
    
    // 设置结果回调
    dialog.setOnResult { result =>
        match (result) {
            case DialogResult.Confirm => println("Login Success!")
            case DialogResult.Cancel => println("Cancelled")
            case _ => ()
        }
    }
    
    // 显示对话框
    dialog.show()
    
    // 将对话框作为窗口内容
    window.setContent(dialog)
    window.show()
    
    app.run()
    return 0
}
