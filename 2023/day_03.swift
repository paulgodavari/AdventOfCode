// day_03.swift
// AdventOfCode
//
// Solution for: https://adventofcode.com/2023/day/3
//
// Copyright (c) 2026 Paul Godavari. All rights reserved.


struct Position: Hashable {
    var row: Int = 0
    var col: Int = 0
}


struct Number: Hashable {
    var position = Position()
    var length: Int = 0
    
    func toInt64(from grid: Grid) -> Int64 {
        var accumulator: Int64 = 0
        for index in 0..<length {
            let c = grid[position.row][position.col + index]
            accumulator = accumulator * 10 + Int64(c.wholeNumberValue!)
        }
        return accumulator
    }
}


struct SearchRange {
    var start: Position
    var stop: Position
}


struct Grid {
    var data: [[Character]]

    var maxRow: Int {
        data.count - 1
    }

    var maxCol: Int {
        data[0].count - 1
    }
    
    init(_ input: String) {
        data = input.split(whereSeparator: \.isNewline).map { Array($0) }
    }
    
    subscript(row: Int) -> [Character] {
        get { data[row] }
        set { data[row] = newValue }
    }
    
    func searchRangeFor(_ number: Number) -> SearchRange {
        SearchRange(start: Position(row: max(0, number.position.row - 1),
                                    col: max(0, number.position.col - 1)),
                    stop: Position(row: min(maxRow, number.position.row + 1),
                                   col: min(maxCol, number.position.col + number.length)))
    }
    
    // The number value is 0 if a number is not adjacent to a symbol,
    // or the real value of the number if it is adjacent to a symbol.
    func numberValue(for number: Number) -> Int64 {
        let range = searchRangeFor(number)

        for row in range.start.row...range.stop.row {
            for col in range.start.col...range.stop.col {
                let c = self[row][col]
                if !c.isNumber && c != "." {
                    return number.toInt64(from: self)
                }
            }
        }
        
        return 0
    }
    
    // Return a list of all the Numbers found in the Grid.
    func numbers() -> [Number] {
        var results = [Number]()
        
        for rowIndex in 0...maxRow {
            var parsingNumber = false
            var number = Number()
            for colIndex in 0...maxCol {
                let c = data[rowIndex][colIndex]
                if c.isNumber {
                    number.length += 1
                    if parsingNumber {
                        continue
                    } else {
                        parsingNumber = true
                        number.position = Position(row: rowIndex, col: colIndex)
                    }
                } else {
                    if parsingNumber {
                        parsingNumber = false
                        results.append(number)
                        number.length = 0
                    }
                }
            }
            if parsingNumber {
                results.append(number)
                number.length = 0
            }
        }
        
        return results
    }
    
    func gearsAdjacentTo(_ number: Number) -> [Position] {
        var results = [Position]()
        
        let range = searchRangeFor(number)
        for row in range.start.row...range.stop.row {
            for col in range.start.col...range.stop.col {
                if data[row][col] == "*" {
                    results.append(Position(row: row, col: col))
                }
            }
        }
        
        return results
    }
}


func day03Part1_2023(input: String, useExample: Bool) -> SwiftSolveResult {
    let grid = Grid(input)
    var sum: Int64 = 0
    
    for number in grid.numbers() {
        sum += grid.numberValue(for: number)
    }
    
    return .answer(sum)
}


func day03Part2_2023(input: String, useExample: Bool) -> SwiftSolveResult {
    let grid = Grid(input)

    var gearsWithNumbers = [Position: [Number]]()
    for number in grid.numbers() {
        for gear in grid.gearsAdjacentTo(number) {
            gearsWithNumbers[gear, default: []].append(number)
        }
    }
    
    var sum: Int64 = 0
    for (_, numbers) in gearsWithNumbers {
        if numbers.count == 2 {
            sum += numbers[0].toInt64(from: grid) * numbers[1].toInt64(from: grid)
        }
    }

    return .answer(sum)
}
