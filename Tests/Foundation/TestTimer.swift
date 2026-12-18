// This source file is part of the Swift.org open source project
//
// Copyright (c) 2014 - 2016 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//

import Synchronization

class TestTimer : XCTestCase {
    func test_timerInit() {
        let fireDate = Date()
        let timeInterval: TimeInterval = 0.3

        let timer = Timer(fire: fireDate, interval: timeInterval, repeats: false) { _ in }
        XCTAssertEqual(timer.fireDate, fireDate)
        XCTAssertEqual(timer.timeInterval, 0, "Time interval should be 0 for a non repeating Timer")
        XCTAssert(timer.isValid)

        let repeatingTimer = Timer(fire: fireDate, interval: timeInterval, repeats: true) { _ in }
        XCTAssertEqual(repeatingTimer.fireDate, fireDate)
        XCTAssertEqual(repeatingTimer.timeInterval, timeInterval)
        XCTAssert(timer.isValid)
    }
    
    func test_timerTickOnce() {
        let flag = Atomic(false)
        
        let dummyTimer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: false) { timer in
            
            let (exchanged, original) = flag.compareExchange(expected: false, desired: true, ordering: .relaxed)
            XCTAssertFalse(original)
            XCTAssertTrue(exchanged)
            timer.invalidate()
        }

        let runLoop = RunLoop.current
        runLoop.add(dummyTimer, forMode: .default)
        runLoop.run(until: Date(timeIntervalSinceNow: 0.05))
        
        XCTAssertTrue(flag.load(ordering: .relaxed))
    }

    func test_timerRepeats() {
        let flag = Mutex(0)
        let interval = TimeInterval(0.1)
        let numberOfRepeats = 3
        let previousInterval = Mutex(Date().timeIntervalSince1970)
        
        let dummyTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { timer in
            XCTAssertEqual(timer.timeInterval, interval)

            let currentInterval = Date().timeIntervalSince1970
            previousInterval.withLock {
                XCTAssertEqual(currentInterval, $0 + interval, accuracy: 0.2)
                $0 = currentInterval
            }
            
            let invalidate = flag.withLock {
                $0 += 1
                if $0 == numberOfRepeats {
                    return true
                } else {
                    return false
                }
            }
            
            if invalidate {
                timer.invalidate()
            }
        }
        
        let runLoop = RunLoop.current
        runLoop.add(dummyTimer, forMode: .default)
        runLoop.run(until: Date(timeIntervalSinceNow: interval * Double(numberOfRepeats + 1)))
        
        flag.withLock {
            XCTAssertEqual($0, numberOfRepeats)
        }
    }

    func test_timerInvalidate() {
        // Only mutated once, protected by behavior of RunLoop validated in this test
        nonisolated(unsafe) var flag = false
        
        let dummyTimer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { timer in
            XCTAssertTrue(timer.isValid)
            XCTAssertFalse(flag) // timer should tick only once
            
            flag = true
            
            timer.invalidate()
            XCTAssertFalse(timer.isValid)
        }
        
        let runLoop = RunLoop.current
        runLoop.add(dummyTimer, forMode: .default)
        runLoop.run(until: Date(timeIntervalSinceNow: 0.05))
        
        XCTAssertTrue(flag)
    }

    // Reports through `onDeinit` when the timer's block, which captures it, is released.
    private final class Canary: Sendable {
        let onDeinit: @Sendable () -> Void
        init(_ onDeinit: @escaping @Sendable () -> Void) { self.onDeinit = onDeinit }
        deinit { onDeinit() }
        func touch() {}
    }

    // Runs the current run loop until `condition` holds or `timeout` passes.
    private func runRunLoop(until condition: () -> Bool, timeout: TimeInterval = 5) {
        let deadline = Date(timeIntervalSinceNow: timeout)
        while !condition() && Date() < deadline {
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.01))
        }
    }

    func test_timerInvalidateReleasesTimerAndBlock() {
        // Only mutated on this thread
        nonisolated(unsafe) var released = false
        weak var weakTimer: Timer?
        do {
            let canary = Canary { released = true }
            let timer = Timer(timeInterval: 3600, repeats: true) { _ in canary.touch() }
            RunLoop.current.add(timer, forMode: .default)
            weakTimer = timer
            timer.invalidate()
        }
        runRunLoop(until: { released && weakTimer == nil }, timeout: 0.5)
        XCTAssertTrue(released, "The block's captures outlived the invalidated timer")
        XCTAssertNil(weakTimer, "The invalidated timer was not freed")
    }

    func test_scheduledTimerLivesUntilInvalidated() {
        // Only mutated on this thread
        nonisolated(unsafe) var released = false
        nonisolated(unsafe) var ticks = 0
        do {
            let canary = Canary { released = true }
            // The caller keeps no reference: the run loop keeps the timer alive.
            _ = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { timer in
                canary.touch()
                ticks += 1
                if ticks == 2 {
                    timer.invalidate()
                }
                // The timer stays usable for the rest of its own callout.
                XCTAssertEqual(timer.isValid, ticks < 2)
            }
        }
        XCTAssertFalse(released, "A scheduled timer must keep its block until it is invalidated")
        runRunLoop(until: { released })
        XCTAssertEqual(ticks, 2)
        XCTAssertTrue(released, "The block's captures outlived the invalidated timer")
    }

    func test_nonRepeatingTimerReleasesBlockAfterFiring() {
        // Only mutated on this thread
        nonisolated(unsafe) var released = false
        nonisolated(unsafe) var fired = false
        do {
            let canary = Canary { released = true }
            _ = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: false) { _ in
                canary.touch()
                fired = true
            }
        }
        XCTAssertFalse(released, "A scheduled timer must keep its block until it fires")
        runRunLoop(until: { fired && released })
        XCTAssertTrue(fired)
        XCTAssertTrue(released, "The block's captures outlived the fired non-repeating timer")
    }

}
