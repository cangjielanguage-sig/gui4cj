/**
 * gui4cj - 数据绑定测试
 * 
 * 测试数据绑定功能。
 */

package gui4cj.test

import std.unittest.*
import std.unittest.testmacro.*
import gui4cj.*

@Test
class TestBindString {
    @TestCase
    func testDefaultValue() {
        let binding = BindString()
        @Assert(binding.get() == "")
    }
    
    @TestCase
    func testInitialValue() {
        let binding = BindString("Hello")
        @Assert(binding.get() == "Hello")
    }
    
    @TestCase
    func testSetValue() {
        let binding = BindString()
        binding.set("World")
        @Assert(binding.get() == "World")
    }
}

@Test
class TestBindInt {
    @TestCase
    func testDefaultValue() {
        let binding = BindInt()
        @Assert(binding.get() == 0)
    }
    
    @TestCase
    func testInitialValue() {
        let binding = BindInt(42)
        @Assert(binding.get() == 42)
    }
}

@Test
class TestBindFloat {
    @TestCase
    func testDefaultValue() {
        let binding = BindFloat()
        @Assert(binding.get() == 0.0)
    }
    
    @TestCase
    func testInitialValue() {
        let binding = BindFloat(3.14)
        @Assert(binding.get() == 3.14)
    }
}

@Test
class TestBindBool {
    @TestCase
    func testDefaultValue() {
        let binding = BindBool()
        @Assert(binding.get() == false)
    }
    
    @TestCase
    func testInitialValue() {
        let binding = BindBool(true)
        @Assert(binding.get() == true)
    }
    
    @TestCase
    func testToggle() {
        let binding = BindBool(false)
        binding.toggle()
        @Assert(binding.get() == true)
        binding.toggle()
        @Assert(binding.get() == false)
    }
}
