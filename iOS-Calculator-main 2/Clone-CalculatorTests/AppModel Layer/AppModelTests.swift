
import XCTest
@testable import Clone_Calculator

class AppModelTests: XCTestCase {
    var sut: CalculatorCore!
    
    override func setUp() {
        super.setUp()
        sut = CalculatorCore()
    }
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
}
