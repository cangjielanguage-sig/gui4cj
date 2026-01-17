/**
 * gui4cj - 类型测试
 * 
 * 测试基本类型的功能。
 */

package gui4cj.test

import std.unittest.*
import std.unittest.testmacro.*
import gui4cj.*

@Test
class TestPosition {
    @TestCase
    func testDefaultConstructor() {
        let pos = Position()
        @Assert(pos.x == 0.0)
        @Assert(pos.y == 0.0)
    }
    
    @TestCase
    func testParameterizedConstructor() {
        let pos = Position(10.0, 20.0)
        @Assert(pos.x == 10.0)
        @Assert(pos.y == 20.0)
    }
    
    @TestCase
    func testAdd() {
        let pos1 = Position(10.0, 20.0)
        let pos2 = Position(5.0, 10.0)
        let result = pos1.add(pos2)
        @Assert(result.x == 15.0)
        @Assert(result.y == 30.0)
    }
}

@Test
class TestSize {
    @TestCase
    func testDefaultConstructor() {
        let size = Size()
        @Assert(size.width == 0.0)
        @Assert(size.height == 0.0)
    }
    
    @TestCase
    func testParameterizedConstructor() {
        let size = Size(100.0, 200.0)
        @Assert(size.width == 100.0)
        @Assert(size.height == 200.0)
    }
    
    @TestCase
    func testIsZero() {
        let zero = Size()
        @Assert(zero.isZero())
        
        let nonZero = Size(10.0, 10.0)
        @Assert(!nonZero.isZero())
    }
}

@Test
class TestRect {
    @TestCase
    func testDefaultConstructor() {
        let rect = Rect()
        @Assert(rect.x == 0.0)
        @Assert(rect.y == 0.0)
        @Assert(rect.width == 0.0)
        @Assert(rect.height == 0.0)
    }
    
    @TestCase
    func testParameterizedConstructor() {
        let rect = Rect(10.0, 20.0, 100.0, 50.0)
        @Assert(rect.x == 10.0)
        @Assert(rect.y == 20.0)
        @Assert(rect.width == 100.0)
        @Assert(rect.height == 50.0)
    }
    
    @TestCase
    func testContainsPoint() {
        let rect = Rect(0.0, 0.0, 100.0, 100.0)
        @Assert(rect.contains(Position(50.0, 50.0)))
        @Assert(rect.contains(Position(0.0, 0.0)))
        @Assert(!rect.contains(Position(-1.0, 50.0)))
    }
}

@Test
class TestColor {
    @TestCase
    func testDefaultConstructor() {
        let color = Color()
        @Assert(color.r == 0.0)
        @Assert(color.g == 0.0)
        @Assert(color.b == 0.0)
        @Assert(color.a == 1.0)
    }
    
    @TestCase
    func testRGBConstructor() {
        let color = Color(1.0, 0.5, 0.0)
        @Assert(color.r == 1.0)
        @Assert(color.g == 0.5)
        @Assert(color.b == 0.0)
        @Assert(color.a == 1.0)
    }
    
    @TestCase
    func testRGBAConstructor() {
        let color = Color(1.0, 0.5, 0.0, 0.5)
        @Assert(color.r == 1.0)
        @Assert(color.g == 0.5)
        @Assert(color.b == 0.0)
        @Assert(color.a == 0.5)
    }
}

@Test
class TestInsets {
    @TestCase
    func testDefaultConstructor() {
        let insets = Insets()
        @Assert(insets.top == 0.0)
        @Assert(insets.right == 0.0)
        @Assert(insets.bottom == 0.0)
        @Assert(insets.left == 0.0)
    }
    
    @TestCase
    func testParameterizedConstructor() {
        let insets = Insets(10.0, 20.0, 30.0, 40.0)
        @Assert(insets.top == 10.0)
        @Assert(insets.right == 20.0)
        @Assert(insets.bottom == 30.0)
        @Assert(insets.left == 40.0)
    }
}
