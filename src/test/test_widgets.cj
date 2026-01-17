/**
 * gui4cj - 组件测试
 * 
 * 测试UI组件的功能。
 */

package gui4cj.test

import std.unittest.*
import std.unittest.testmacro.*
import gui4cj.*

@Test
class TestLabel {
    @TestCase
    func testDefaultLabel() {
        let lbl = Label()
        @Assert(lbl.text() == "")
    }
    
    @TestCase
    func testLabelWithText() {
        let lbl = Label("Hello")
        @Assert(lbl.text() == "Hello")
    }
    
    @TestCase
    func testSetText() {
        let lbl = Label()
        lbl.setText("World")
        @Assert(lbl.text() == "World")
    }
}

@Test
class TestButton {
    @TestCase
    func testDefaultButton() {
        let btn = Button()
        @Assert(btn.text() == "")
    }
    
    @TestCase
    func testButtonWithText() {
        let btn = Button("Click Me")
        @Assert(btn.text() == "Click Me")
    }
    
    @TestCase
    func testDisabled() {
        let btn = Button("Test")
        @Assert(!btn.disabled())
        btn.disable()
        @Assert(btn.disabled())
        btn.enable()
        @Assert(!btn.disabled())
    }
}

@Test
class TestEntry {
    @TestCase
    func testDefaultEntry() {
        let entry = Entry()
        @Assert(entry.text() == "")
    }
    
    @TestCase
    func testSetText() {
        let entry = Entry()
        entry.setText("Hello")
        @Assert(entry.text() == "Hello")
    }
    
    @TestCase
    func testPlaceholder() {
        let entry = Entry()
        entry.setPlaceholder("请输入...")
        @Assert(entry.placeholder() == "请输入...")
    }
}

@Test
class TestCheck {
    @TestCase
    func testDefaultCheck() {
        let check = Check()
        @Assert(!check.checked())
    }
    
    @TestCase
    func testSetChecked() {
        let check = Check()
        check.setChecked(true)
        @Assert(check.checked())
    }
    
    @TestCase
    func testToggle() {
        let check = Check()
        @Assert(!check.checked())
        check.toggle()
        @Assert(check.checked())
        check.toggle()
        @Assert(!check.checked())
    }
}

@Test
class TestSlider {
    @TestCase
    func testDefaultSlider() {
        let slider = Slider()
        @Assert(slider.value() == 0.0)
        @Assert(slider.min() == 0.0)
        @Assert(slider.max() == 100.0)
    }
    
    @TestCase
    func testSetValue() {
        let slider = Slider()
        slider.setValue(50.0)
        @Assert(slider.value() == 50.0)
    }
    
    @TestCase
    func testValueClamping() {
        let slider = Slider()
        slider.setValue(150.0)
        @Assert(slider.value() == 100.0)
        slider.setValue(-10.0)
        @Assert(slider.value() == 0.0)
    }
}

@Test
class TestProgressBar {
    @TestCase
    func testDefaultProgressBar() {
        let progress = ProgressBar()
        @Assert(progress.value() == 0.0)
    }
    
    @TestCase
    func testSetValue() {
        let progress = ProgressBar()
        progress.setValue(0.5)
        @Assert(progress.value() == 0.5)
    }
}
