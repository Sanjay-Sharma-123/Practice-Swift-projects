import Foundation
/*
 let label = "The width is "
let width = 94
let widthLabel = label + String(width)

let apples = 3
let oranges = 5
let appleSummary = "I have \(apples) apples."
let fruitSummary = "I have \(apples + oranges) pieces of fruit."

let apple = 3.5
let orange = 5
let appleSummar = "I have \(apple) apples."
let fruitSummar = "I have \(apple + Double(orange)) pieces of fruit."

let quotation = """
I said I have \(apples) apples.
And then I said I have \(apples + oranges) pieces of fruit.
"""
print(quotation)

//  Use of array
var fruits = [
    "Mango",
    "grape",
    "guaua"
]
// get item index 1 from the fruits array
print(fruits[1])
// assign papaya on index 1 of the fruits array
fruits[1] = "papaya"
// Add the new element in the fruits array
fruits.append("Banana")
fruits


// Use of Dictionary
var numbers = [
    "1": "one",
    "2": "two",
    "3": "three",
    "4": "four"
]

// See value through key
numbers["3"]
// Change the value of dictionary through key
numbers["4"] = "Four"
// Add Key value in numbers dictionary
numbers["5"]  =  "Five"
numbers

var optionalString: String? = "Hello"
print(optionalString == nil)
// Prints "false"

var optionalName: String? = nil
var greeting = "Hello!"
if let name = optionalName {
    greeting = "Hello, \(name)"
}
else {
    let name = optionalName
    greeting = "Hello, \(name ?? "9")"
}


var total = 0
for i in 0..<4 {
    total += i
}
print(total)

func greet(_ person: String, on day: String) -> String {
    return "Hello \(person), today is \(day)."
}
greet("Bob", on: "Thursday")


let person = ("Paul", 30) // Unnamed Tuple
print("Name is \(person.0) age is  \(person.1)")

func calculateStatistics(scores: [Int]) -> (min: Int, max: Int, sum: Int) {
    var min = scores[0]
    var max = scores[0]
    var sum = 0
    
    for score in scores {
        if score > max {
            max = score
        } else if score < min {
            min = score
        }
        sum += score
    }
    
    return (min, max, sum)
}
let statistics = calculateStatistics(scores: [5, 3, 100, 3, 9])
print(statistics.sum)
// Prints "120"
print(statistics.2)

func makeIncrementer() -> ((Int) -> Int) {
    func addOne(number: Int) -> Int {
        return 1 + number
    }
    return addOne
}
var increment = makeIncrementer()
increment(7)

let sortedNumbers = numbers.sorted { $0 < $1 }
print(sortedNumbers)

enum Rank: Int {
case ace = 1
case two, three, four, five, six, seven, eight, nine, ten
case jack, queen, king
    
    func simpleDescription() -> String {
        switch self {
        case .ace:
            return "ace"
        case .jack:
            return "jack"
        case .queen:
            return "queen"
        case .king:
            return "king"
        default:
            return String(self.rawValue)
        }
    }
}
let ace = Rank.ace
let aceRawValue = ace.rawValue

if let convertedRank = Rank(rawValue: 2) {
    let threeDescription = convertedRank.simpleDescription()
}

enum Suit {
case spades, hearts, diamonds, clubs
    
    func simpleDescription() -> String {
        switch self {
        case .spades:
            return "spades"
        case .hearts:
            return "hearts"
        case .diamonds:
            return "diamonds"
        case .clubs:
            return "clubs"
        }
    }
}
let hearts = Suit.hearts
let heartsDescription = hearts.simpleDescription()

let minValue = UInt8.min  // minValue is equal to 0, and is of type UInt8
let maxValue = UInt8.max  // maxValue is equal to 255, and is of type UInt8”


// Initializing variable and assigning
// an integer value to it.
var intNumber: Int = 789

// Initializing variable and Converting integer
// variable to string and assigning to it.
var intNumberToString: String = String(intNumber)

// Display output
print("Integer Value = \(intNumber) of type \(type(of: intNumber))")
print("String Value = \(intNumberToString) of type \(type(of: intNumberToString))")

let twoThousand: UInt16 = 2_000
let one: Int8 = 1
let twoThousandAndOne = twoThousand + UInt16(one)
print("\(type(of: twoThousandAndOne))")

let http404Error = (404, "Not Found")
print("The status code is \(http404Error.0)")
print("The status code is \(http404Error.1)")
print("The status code is \(http404Error.self)")


let (statusCode, statusMessage) = http404Error
print("The status code is \(statusCode)")
// Prints "The status code is 404"
print("The status message is \(statusMessage)")
// Prints "The status message is Not Found

let (justTheStatusCode, _) = http404Error
print("The status code is \(justTheStatusCode)")
// Prints "The status code is 404


var http200Status = (statusCode: 200, description: "OK")
print(http200Status)

http200Status = (statusCode: 100, description: "NOT OK")
print(http200Status)
*/

let possibleNumber = "123"
let convertedNumber = Int(possibleNumber)

var serverResponseCode: Int? = 404
// serverResponseCode contains an actual Int value of 404
serverResponseCode = nil
// serverResponseCode now contains no value


var surveyAnswer: String?
// surveyAnswer is automatically set to nil

if convertedNumber != nil {
    print("convertedNumber contains some integer value.")
}
// Prints "convertedNumber contains some integer value.

if convertedNumber != nil {
    print("convertedNumber has an integer value of \(convertedNumber!).")
}
// Prints "convertedNumber has an integer value of 123.


if let actualNumber = Int(possibleNumber) {
    print("The string \" \(possibleNumber)\" has an integer value of \(actualNumber)")
} else {
    print("The string \"\(possibleNumber)\" couldn't be converted to an integer")
}

let myNumber = Int(possibleNumber)
// Here, myNumber is an optional integer
if let myNumber = myNumber {
    // Here, myNumber is a non-optional integer
    print("My number is \(myNumber)")
}
// Prints "My number is 123

if let myNumber {
    print("My number is \(myNumber)")
}
// Prints "My number is 123

if let firstNumber = Int("4"), let secondNumber = Int("42"), firstNumber < secondNumber && secondNumber < 100 {
    print("\(firstNumber) < \(secondNumber) < 100")
}
// Prints "4 < 42 < 100"

if let firstNumber = Int("4") {
    if let secondNumber = Int("42") {
        if firstNumber < secondNumber && secondNumber < 100 {
            print("\(firstNumber) < \(secondNumber) < 100")
        }
    }
}
// Prints "4 < 42 < 100

let possibleString: String? = "An optional string."
let forcedString: String = possibleString! // requires an exclamation point

let assumedString: String! = "An implicitly unwrapped optional string."
let implicitString: String = assumedString // no need for an exclamation point
let optionalString = assumedString

if assumedString != nil {
    print(assumedString!)
}

func canThrowAnError() throws {
    // this function may or may not throw an error
}

let age = -3
//assert(age >= 0, "A person's age can't be less than zero.")
// This assertion fails because -3 isn't >= 0.

//assert(age >= 0)

//if age > 10 {
//    print("You can ride the roller-coaster or the ferris wheel.")
//} else if age >= 0 {
//    print("You can ride the ferris wheel.")
//} else {
//    assertionFailure("A person's age can't be less than zero.")
//}

// In the implementation of a subscript...
//precondition(index > 0, "Index must be greater than zero.")
            
/*
 let three = 100
let minusThree = -three       // minusThree equals -3
let plusThree = -minusThree   // plusThree equals 3, or "minus minus three

let wiseWords = "\"Imagination is more important than knowledge\" - Einstein"
// "Imagination is more important than knowledge" - Einstein
let dollarSign = "\u{24}"        // $,  Unicode scalar U+0024
let blackHeart = "\u{2665}"      // ♥,  Unicode scalar U+2665
let sparklingHeart = "\u{1F496}" // 💖, Unicode scalar U+1F496

let threeDoubleQuotationMarks = """
Escaping the first quotation mark \"""
Escaping all three quotation marks \"\"\"
"""

let threeMoreDoubleQuotationMarks = #"""
Here are three more double quotes: """
"""#

var emptyString = ""               // empty string literal
var anotherEmptyString = String()  // initializer syntax
                                   // these two strings are both empty, and are equivalent to each other”

let exclamationMark: Character = "!"
let catCharacters: [Character] = ["C", "a", "t", "!", "🐱"]
let catString = String(catCharacters)
print(catString)
// Prints "Cat!🐱"

let string1 = "hello"
let string2 = " there"
var welcome = string1 + string2
welcome.append(exclamationMark)


var shoppingList = ["Eggs", "Milk","s", "d","f", "g", "b", "c"]
shoppingList[4...6] = ["Bananas"]

print(shoppingList)
shoppingList.insert("Maple Syrup", at: 2)
let mapleSyrup = shoppingList.remove(at: 0)

shoppingList.enumerated()
print(shoppingList)



let oddDigits: Set = [1, 3, 5, 7, 9]
let evenDigits: Set = [0, 2, 4, 6, 8]
let singleDigitPrimeNumbers: Set = [2, 3, 5, 7]

oddDigits.union(evenDigits).sorted()

oddDigits.intersection(evenDigits).sorted()

oddDigits.subtracting(singleDigitPrimeNumbers).sorted()

oddDigits.symmetricDifference(singleDigitPrimeNumbers).sorted()

let array = ["b","d", "c", "a"]
array.sorted()

let numberOfLegs = ["spider": 8, "ant": 6, "cat": 4]
for (animalName, legCount) in numberOfLegs {
    print("\(animalName)s have \(legCount) legs")
}


for index in 1...5 {
    print("\(index) times 5 is \(index * 5)")
}

let base = 3
let power = 10
var answer = 1
for _ in 1...power {
    answer *= base
}
print("\(base) to the power of \(power) is \(answer)")
*/


class StepCounter {
    var totalSteps: Int = 0 {
        willSet(newTotalSteps) {
            print("About to set totalSteps to \(newTotalSteps)")
        }
        didSet {
            if totalSteps > oldValue  {
                print("Added \(totalSteps - oldValue) steps")
            }
        }
    }
}
let stepCounter = StepCounter()
stepCounter.totalSteps = 200
// About to set totalSteps to 200
// Added 200 steps
stepCounter.totalSteps = 360
// About to set totalSteps to 360
// Added 160 steps
stepCounter.totalSteps = 896
// About to set totalSteps to 896
// Added 536 steps
