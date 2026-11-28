//
//  Created by ktiays on 2024/11/20.
//  Copyright (c) 2024 ktiays. All rights reserved.
//

import SwiftUI
import Testing

@testable import Respring

@inlinable
func with(_ body: () -> Void) {
    body()
}

public struct SpringRepresentation: Equatable, CustomStringConvertible {
    public var angularFrequency: Double = 0
    public var decayConstant: Double = 0
    public var delay: Double = 0
    public var mass: Double = 1
    
    public var description: String {
        "Spring(angularFrequency: \(angularFrequency), decayConstant: \(decayConstant), delay: \(delay), mass: \(mass))"
    }
    
    @available(iOS 17.0, macOS 14.0, *)
    public init(_ spring: SwiftUI.Spring) {
        Mirror(reflecting: spring).children.forEach { child in
            if let label = child.label {
                switch label {
                case "angularFrequency":
                    angularFrequency = child.value as! Double
                case "decayConstant":
                    decayConstant = child.value as! Double
                case "delay":
                    delay = child.value as! Double
                case "_mass":
                    mass = child.value as! Double
                default:
                    break
                }
            }
        }
    }
    
    public init(_ spring: Respring.Spring) {
        angularFrequency = spring.angularFrequency
        decayConstant = spring.decayConstant
        delay = spring.delay
        mass = spring._mass
    }
}

@available(iOS 17.0, macOS 14.0, *)
private func makeDelayedSwiftUISpring(_ spring: SwiftUI.Spring, delay: TimeInterval) -> SwiftUI.Spring? {
    let labels = Mirror(reflecting: spring).children.compactMap(\.label)
    guard labels == ["angularFrequency", "decayConstant", "delay", "_mass"],
          MemoryLayout<SwiftUI.Spring>.size == MemoryLayout<Double>.size * 4
    else {
        return nil
    }
    var copy = spring
    withUnsafeMutableBytes(of: &copy) { buffer in
        buffer.storeBytes(of: delay, toByteOffset: MemoryLayout<Double>.size * 2, as: Double.self)
    }
    return copy
}

@available(iOS 17.0, macOS 14.0, *)
@inlinable
func == (_ lhs: Respring.Spring, _ rhs: SwiftUI.Spring) -> Bool {
    SpringRepresentation(lhs) == SpringRepresentation(rhs)
}

@available(iOS 17.0, macOS 14.0, *)
@inlinable
func != (_ lhs: Respring.Spring, _ rhs: SwiftUI.Spring) -> Bool {
    !(SpringRepresentation(lhs) == SpringRepresentation(rhs))
}

@available(iOS 17.0, macOS 14.0, *)
@Test func durationBounce() {
    with {
        let spring = SwiftUI.Spring()
        let respring = Respring.Spring()
        #expect(respring == spring)
        #expect(respring.bounce == spring.bounce)
        #expect(respring.duration == spring.duration)
    }
    with {
        let spring = SwiftUI.Spring(duration: 0.7, bounce: 0.2)
        let respring = Respring.Spring(duration: 0.7, bounce: 0.2)
        #expect(respring == spring)
        #expect(respring.bounce == spring.bounce)
        #expect(respring.duration == spring.duration)
    }
    with {
        let spring = SwiftUI.Spring(duration: 0.3, bounce: 1.2)
        let respring = Respring.Spring(duration: 0.3, bounce: 1.2)
        #expect(respring == spring)
        #expect(respring.bounce == spring.bounce)
        #expect(respring.duration == spring.duration)
    }
    with {
        let spring = SwiftUI.Spring(duration: 0.7, bounce: -0.2)
        let respring = Respring.Spring(duration: 0.7, bounce: -0.2)
        #expect(respring == spring)
        #expect(respring.bounce == spring.bounce)
        #expect(respring.duration == spring.duration)
    }
    with {
        let spring = SwiftUI.Spring(duration: 0.7, bounce: -1.2)
        let respring = Respring.Spring(duration: 0.7, bounce: -1.2)
        #expect(respring == spring)
        #expect(respring.bounce.isNaN && spring.bounce.isNaN)
        #expect(respring.duration.isNaN && spring.duration.isNaN)
    }
}

@available(iOS 17.0, macOS 14.0, *)
@Test func responseDampingRatio() {
    with {
        let spring = SwiftUI.Spring(response: 0.4, dampingRatio: 0.8)
        let respring = Respring.Spring(response: 0.4, dampingRatio: 0.8)
        #expect(respring == spring)
        #expect(respring.response == spring.response)
        #expect(respring.dampingRatio == spring.dampingRatio)
    }
    with {
        let spring = SwiftUI.Spring(response: 0.2, dampingRatio: 1.8)
        let respring = Respring.Spring(response: 0.2, dampingRatio: 1.8)
        #expect(respring == spring)
        #expect(respring.response == spring.response)
        #expect(respring.dampingRatio == spring.dampingRatio)
    }
    with {
        let spring = SwiftUI.Spring(response: 1.3, dampingRatio: -0.1)
        let respring = Respring.Spring(response: 1.3, dampingRatio: -0.1)
        #expect(respring == spring)
        #expect(respring.response == spring.response)
        #expect(respring.dampingRatio == spring.dampingRatio)
    }
    with {
        let spring = SwiftUI.Spring(response: 1, dampingRatio: 1)
        let respring = Respring.Spring(response: 1, dampingRatio: 1)
        #expect(respring == spring)
        #expect(respring.response == spring.response)
        #expect(respring.dampingRatio == spring.dampingRatio)
    }
}

@available(iOS 17.0, macOS 14.0, *)
@Test func massStiffnessDamping() {
    with {
        let spring = SwiftUI.Spring(mass: 1, stiffness: 0.5, damping: 0.7)
        let respring = Respring.Spring(mass: 1, stiffness: 0.5, damping: 0.7)
        #expect(respring == spring)
        #expect(respring.stiffness == spring.stiffness)
        #expect(respring.damping == spring.damping)
    }
    with {
        let spring = SwiftUI.Spring(mass: 0.6, stiffness: 120, damping: 1.1)
        let respring = Respring.Spring(mass: 0.6, stiffness: 120, damping: 1.1)
        #expect(respring == spring)
        #expect(respring.stiffness == spring.stiffness)
        #expect(respring.damping == spring.damping)
    }
    with {
        let spring = SwiftUI.Spring(mass: 0.6, stiffness: 120, damping: 1.1, allowOverDamping: true)
        let respring = Respring.Spring(mass: 0.6, stiffness: 120, damping: 1.1, allowOverDamping: true)
        #expect(respring == spring)
        #expect(respring.stiffness == spring.stiffness)
        #expect(respring.damping == spring.damping)
    }
    with {
        let spring = SwiftUI.Spring(mass: 0.6, stiffness: 0.1, damping: 10, allowOverDamping: true)
        let respring = Respring.Spring(mass: 0.6, stiffness: 0.1, damping: 10, allowOverDamping: true)
        #expect(respring == spring)
        #expect(respring.stiffness == spring.stiffness)
        #expect(respring.damping == spring.damping)
    }
    with {
        let spring = SwiftUI.Spring(mass: 0, stiffness: 50, damping: 0.4)
        let respring = Respring.Spring(mass: 0, stiffness: 50, damping: 0.4)
        #expect(respring.stiffness.isNaN && spring.stiffness.isNaN)
        #expect(respring.damping.isNaN && spring.damping.isNaN)
    }
}

@available(iOS 17.0, macOS 14.0, *)
@Test func settlingDurationDampingRatio() {
    with {
        let spring = SwiftUI.Spring(settlingDuration: 0.5, dampingRatio: 0.3)
        let respring = Respring.Spring(settlingDuration: 0.5, dampingRatio: 0.3)
        #expect(respring == spring)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: 0.4, dampingRatio: 0.8)
        let respring = Respring.Spring(settlingDuration: 0.4, dampingRatio: 0.8)
        #expect(respring == spring)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: 0.1, dampingRatio: 0.1)
        let respring = Respring.Spring(settlingDuration: 0.1, dampingRatio: 0.1)
        #expect(respring == spring)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: 0.456, dampingRatio: 0.321)
        let respring = Respring.Spring(settlingDuration: 0.456, dampingRatio: 0.321)
        #expect(respring == spring)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: 11, dampingRatio: 0.9)
        let respring = Respring.Spring(settlingDuration: 11, dampingRatio: 0.9)
        #expect(respring == spring)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: 2, dampingRatio: 20)
        let respring = Respring.Spring(settlingDuration: 2, dampingRatio: 20)
        #expect(respring == spring)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: 0, dampingRatio: 0)
        let respring = Respring.Spring(settlingDuration: 0, dampingRatio: 0)
        let springRepresentation = SpringRepresentation(spring)
        let respringRepresentation = SpringRepresentation(respring)
        #expect(springRepresentation.angularFrequency.isNaN && respringRepresentation.angularFrequency.isNaN)
        #expect(springRepresentation.decayConstant.isNaN && respringRepresentation.decayConstant.isNaN)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: .infinity, dampingRatio: .infinity)
        let respring = Respring.Spring(settlingDuration: .infinity, dampingRatio: .infinity)
        #expect(respring == spring)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: .nan, dampingRatio: .nan)
        let respring = Respring.Spring(settlingDuration: .nan, dampingRatio: .nan)
        let springRepresentation = SpringRepresentation(spring)
        let respringRepresentation = SpringRepresentation(respring)
        #expect(springRepresentation.angularFrequency.isNaN && respringRepresentation.angularFrequency.isNaN)
        #expect(springRepresentation.decayConstant.isNaN && respringRepresentation.decayConstant.isNaN)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: -.infinity, dampingRatio: -.infinity)
        let respring = Respring.Spring(settlingDuration: -.infinity, dampingRatio: -.infinity)
        let springRepresentation = SpringRepresentation(spring)
        let respringRepresentation = SpringRepresentation(respring)
        #expect(springRepresentation.angularFrequency.isNaN && respringRepresentation.angularFrequency.isNaN)
        #expect(springRepresentation.decayConstant.isNaN && respringRepresentation.decayConstant.isNaN)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: -.infinity, dampingRatio: .infinity)
        let respring = Respring.Spring(settlingDuration: -.infinity, dampingRatio: .infinity)
        #expect(respring == spring)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: .infinity, dampingRatio: -.infinity)
        let respring = Respring.Spring(settlingDuration: .infinity, dampingRatio: -.infinity)
        let springRepresentation = SpringRepresentation(spring)
        let respringRepresentation = SpringRepresentation(respring)
        #expect(springRepresentation.angularFrequency.isNaN && respringRepresentation.angularFrequency.isNaN)
        #expect(springRepresentation.decayConstant.isNaN && respringRepresentation.decayConstant.isNaN)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: 0, dampingRatio: .infinity)
        let respring = Respring.Spring(settlingDuration: 0, dampingRatio: .infinity)
        #expect(respring == spring)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: .infinity, dampingRatio: 0)
        let respring = Respring.Spring(settlingDuration: .infinity, dampingRatio: 0)
        let springRepresentation = SpringRepresentation(spring)
        let respringRepresentation = SpringRepresentation(respring)
        #expect(springRepresentation.angularFrequency.isNaN && respringRepresentation.angularFrequency.isNaN)
        #expect(springRepresentation.decayConstant.isNaN && respringRepresentation.decayConstant.isNaN)
    }
    with {
        let spring = SwiftUI.Spring(settlingDuration: 1e2, dampingRatio: 1e3)
        let respring = Respring.Spring(settlingDuration: 1e2, dampingRatio: 1e3)
        #expect(respring == spring)
    }
}

@available(iOS 17.0, macOS 14.0, *)
@Test func vectorArithmetic() {
    with {
        let spring = SwiftUI.Spring()
        let respring = Respring.Spring()
        
        let springValue = spring.value(target: 1.2, time: 0.2)
        let respringValue = respring.value(target: 1.2, time: 0.2)
        #expect(springValue == respringValue)
        
        let springForce = spring.force(target: 0.2, position: 1, velocity: -0.2)
        let respringForce = respring.force(target: 0.2, position: 1, velocity: -0.2)
        #expect(springForce == respringForce)
        
        let springVelocity = spring.velocity(target: 1.2, initialVelocity: 0.1, time: 0.2)
        let respringVelocity = respring.velocity(target: 1.2, initialVelocity: 0.1, time: 0.2)
        #expect(springVelocity == respringVelocity)
        
        let springSettlingDuration = spring.settlingDuration
        let respringSettlingDuration = respring.settlingDuration
        #expect(springSettlingDuration == respringSettlingDuration)
        
        with {
            var springValue: Double = 0
            var springVelocity: Double = 0
            var respringValue: Double = 0
            var respringVelocity: Double = 0
            spring.update(value: &springValue, velocity: &springVelocity, target: 1.2, deltaTime: 0.16)
            respring.update(value: &respringValue, velocity: &respringVelocity, target: 1.2, deltaTime: 0.16)
            #expect(springValue == respringValue)
            
            spring.update(value: &springValue, velocity: &springVelocity, target: 1.2, deltaTime: 0.16)
            respring.update(value: &respringValue, velocity: &respringVelocity, target: 1.2, deltaTime: 0.16)
            #expect(springValue == respringValue)
            
            spring.update(value: &springValue, velocity: &springVelocity, target: 1.2, deltaTime: 0.16)
            respring.update(value: &respringValue, velocity: &respringVelocity, target: 1.2, deltaTime: 0.16)
            #expect(springValue == respringValue)
            
            spring.update(value: &springValue, velocity: &springVelocity, target: 1.2, deltaTime: 1)
            respring.update(value: &respringValue, velocity: &respringVelocity, target: 1.2, deltaTime: 1)
            #expect(springValue == respringValue)
        }
    }
    with {
        let spring = SwiftUI.Spring(duration: 0.7, bounce: 0.2)
        let respring = Respring.Spring(duration: 0.7, bounce: 0.2)
        
        let springValue = spring.value(target: 1.2, initialVelocity: 0.1, time: 0.2)
        let respringValue = respring.value(target: 1.2, initialVelocity: 0.1, time: 0.2)
        #expect(springValue == respringValue)
        
        let springForce = spring.force(target: 1.2, position: 0.1, velocity: 0.2)
        let respringForce = respring.force(target: 1.2, position: 0.1, velocity: 0.2)
        #expect(springForce == respringForce)
        
        let springVelocity = spring.velocity(target: 1.2, initialVelocity: 0.1, time: 0.2)
        let respringVelocity = respring.velocity(target: 1.2, initialVelocity: 0.1, time: 0.2)
        #expect(springVelocity == respringVelocity)
        
        let springSettlingDuration = spring.settlingDuration(target: 1.2, initialVelocity: 0.1, epsilon: 0.001)
        let respringSettlingDuration = respring.settlingDuration(target: 1.2, initialVelocity: 0.1, epsilon: 0.001)
        #expect(springSettlingDuration == respringSettlingDuration)
    }
    with {
        let spring = SwiftUI.Spring()
        let respring = Respring.Spring()
        
        let springValue = spring.value(target: 1.2, time: 0.2)
        let respringValue = respring.value(target: 1.2, time: 0.2)
        #expect(springValue == respringValue)
        
        let springForce = spring.force(target: 1, position: 0.3, velocity: 0)
        let respringForce = respring.force(target: 1, position: 0.3, velocity: 0)
        #expect(springForce == respringForce)
        
        let springSettlingDuration = spring.settlingDuration(target: 10, initialVelocity: 1, epsilon: 0.01)
        let respringSettlingDuration = respring.settlingDuration(target: 10, initialVelocity: 1, epsilon: 0.01)
        #expect(springSettlingDuration == respringSettlingDuration)
    }
    with {
        let spring = SwiftUI.Spring(duration: 0.7, bounce: -0.2)
        let respring = Respring.Spring(duration: 0.7, bounce: -0.2)
        
        let springValue = spring.value(target: 1.2, time: 0.2)
        let respringValue = respring.value(target: 1.2, time: 0.2)
        #expect(springValue == respringValue)
        
        let springForce = spring.force(target: 0.2, position: 1, velocity: -0.2)
        let respringForce = respring.force(target: 0.2, position: 1, velocity: -0.2)
        #expect(springForce == respringForce)
        
        let springVelocity = spring.velocity(target: 1.2, initialVelocity: 0.1, time: 0.2)
        let respringVelocity = respring.velocity(target: 1.2, initialVelocity: 0.1, time: 0.2)
        // SwiftUI's overdamped velocity erroneously adds `+target`; Respring fixes this bug.
        #expect(abs(respringVelocity - (springVelocity - 1.2)) < 1e-12)
        
        #expect(spring.settlingDuration == respring.settlingDuration)
        
        let springSettlingDuration = spring.settlingDuration(target: 10, initialVelocity: 1, epsilon: 0.01)
        let respringSettlingDuration = respring.settlingDuration(target: 10, initialVelocity: 1, epsilon: 0.01)
        #expect(springSettlingDuration == respringSettlingDuration)
    }
    with {
        let spring = SwiftUI.Spring(mass: 0.6, stiffness: 0.1, damping: 10, allowOverDamping: true)
        let respring = Respring.Spring(mass: 0.6, stiffness: 0.1, damping: 10, allowOverDamping: true)
        
        let springValue = spring.value(target: 2, time: 0.3)
        let respringValue = respring.value(target: 2, time: 0.3)
        #expect(springValue == respringValue)
        
        let springForce = spring.force(target: 0.2, position: 1, velocity: -0.2)
        let respringForce = respring.force(target: 0.2, position: 1, velocity: -0.2)
        #expect(springForce == respringForce)
        
        #expect(spring.settlingDuration == respring.settlingDuration)
        
        let springSettlingDuration = spring.settlingDuration(target: 0.2, initialVelocity: 0, epsilon: 0.001)
        let respringSettlingDuration = respring.settlingDuration(target: 0.2, initialVelocity: 0, epsilon: 0.001)
        #expect(springSettlingDuration == respringSettlingDuration)
    }
}

@available(iOS 17.0, macOS 14.0, *)
@Test func overdampedVelocity() {
    let spring = SwiftUI.Spring(mass: 1, stiffness: 100, damping: 30, allowOverDamping: true)
    let respring = Respring.Spring(mass: 1, stiffness: 100, damping: 30, allowOverDamping: true)
    #expect(respring == spring)

    let target: Double = 100
    let guardTimes: [TimeInterval] = [-0.05, 0, .nan]
    let positiveTimes: [TimeInterval] = [0.05, 0.1, 0.3, 1.0]
    let h: TimeInterval = 1e-6

    for initialVelocity in [0.0, 12.5] {
        // For time <= 0 or NaN, both value and velocity match SwiftUI exactly.
        for time in guardTimes {
            #expect(
                respring.value(target: target, initialVelocity: initialVelocity, time: time)
                    == spring.value(target: target, initialVelocity: initialVelocity, time: time)
            )
            #expect(
                respring.velocity(target: target, initialVelocity: initialVelocity, time: time)
                    == spring.velocity(target: target, initialVelocity: initialVelocity, time: time)
            )
        }

        // Velocity is continuous at t -> 0+ (no +target jump).
        let nearZeroVelocity = respring.velocity(target: target, initialVelocity: initialVelocity, time: 1e-9)
        #expect(abs(nearZeroVelocity - initialVelocity) < 1e-4)

        // Position matches SwiftUI bit-for-bit; velocity matches the true derivative of value
        // and differs from SwiftUI by SwiftUI's erroneous `+target` offset.
        for time in positiveTimes {
            #expect(
                respring.value(target: target, initialVelocity: initialVelocity, time: time)
                    == spring.value(target: target, initialVelocity: initialVelocity, time: time)
            )

            let respringVelocity = respring.velocity(target: target, initialVelocity: initialVelocity, time: time)
            let springVelocity = spring.velocity(target: target, initialVelocity: initialVelocity, time: time)
            let numericalDerivative =
                (respring.value(target: target, initialVelocity: initialVelocity, time: time + h)
                    - respring.value(target: target, initialVelocity: initialVelocity, time: time - h))
                / (2 * h)

            #expect(abs(respringVelocity - numericalDerivative) < 1e-5)
            #expect(abs(respringVelocity - (springVelocity - target)) < 1e-11)
        }

        // Velocity decays to 0 as time -> +infinity (SwiftUI stays near `target`).
        #expect(abs(respring.velocity(target: target, initialVelocity: initialVelocity, time: 20.0)) < 1e-12)
    }

    // Multi-step update is self-consistent with closed-form value & velocity.
    var respringValue: Double = 0
    var respringVelocity: Double = 0
    for _ in 0..<5 {
        respring.update(value: &respringValue, velocity: &respringVelocity, target: target, deltaTime: 0.05)
    }
    #expect(abs(respringValue - respring.value(target: target, initialVelocity: 0, time: 0.25)) < 1e-12)
    #expect(abs(respringVelocity - respring.velocity(target: target, initialVelocity: 0, time: 0.25)) < 1e-12)
}

@available(iOS 17.0, macOS 14.0, *)
@Test func delay() {
    let pairs: [(SwiftUI.Spring, Respring.Spring)] = [
        (SwiftUI.Spring(duration: 0.5, bounce: 0.0), Respring.Spring(duration: 0.5, bounce: 0.0)),
        (SwiftUI.Spring(duration: 0.7, bounce: 0.2), Respring.Spring(duration: 0.7, bounce: 0.2)),
        (SwiftUI.Spring(duration: 0.7, bounce: -0.2), Respring.Spring(duration: 0.7, bounce: -0.2)),
        (
            SwiftUI.Spring(mass: 1, stiffness: 100, damping: 30, allowOverDamping: true),
            Respring.Spring(mass: 1, stiffness: 100, damping: 30, allowOverDamping: true)
        ),
    ]

    let delays: [TimeInterval] = [-0.1, 0.0, 0.3, .nan]
    let times: [TimeInterval] = [-0.2, -0.1, 0.0, 0.2, 0.3, 0.35, 0.5, 1.0, .nan]

    for (baseSpring, baseRespring) in pairs {
        #expect(baseRespring.delay == 0)
        #expect(baseRespring == baseSpring)

        let isOverdamped = baseRespring.angularFrequency < 0

        for delay in delays {
            let respring = baseRespring.delay(delay)
            if delay.isNaN {
                #expect(respring.delay.isNaN)
            } else {
                #expect(respring.delay == delay)
            }

            guard let spring = makeDelayedSwiftUISpring(baseSpring, delay: delay) else {
                continue
            }

            if !delay.isNaN {
                #expect(respring == spring)
            }

            for initialVelocity in [0.0, 12.5] {
                for time in times {
                    let target = 100.0
                    #expect(
                        respring.value(target: target, initialVelocity: initialVelocity, time: time)
                            == spring.value(target: target, initialVelocity: initialVelocity, time: time)
                    )

                    let rVel = respring.velocity(target: target, initialVelocity: initialVelocity, time: time)
                    let sVel = spring.velocity(target: target, initialVelocity: initialVelocity, time: time)
                    if isOverdamped && time > delay {
                        // SwiftUI's overdamped velocity carries an erroneous `+target` offset for `time > delay`.
                        #expect(abs(rVel - (sVel - target)) < 1e-11)
                        #expect(
                            rVel == baseRespring.velocity(
                                target: target,
                                initialVelocity: initialVelocity,
                                time: time - delay
                            )
                        )
                    } else {
                        #expect(rVel == sVel)
                    }
                }
            }

            let springSettling = spring.settlingDuration
            let respringSettling = respring.settlingDuration
            if springSettling.isNaN {
                #expect(respringSettling.isNaN)
            } else {
                #expect(respringSettling == springSettling)
            }

            let springCustomSettling = spring.settlingDuration(target: 10.0, initialVelocity: 1.0, epsilon: 0.01)
            let respringCustomSettling = respring.settlingDuration(target: 10.0, initialVelocity: 1.0, epsilon: 0.01)
            if springCustomSettling.isNaN {
                #expect(respringCustomSettling.isNaN)
            } else {
                #expect(respringCustomSettling == springCustomSettling)
            }

            #expect(
                respring.force(target: 1.2, position: 0.3, velocity: -0.2)
                    == spring.force(target: 1.2, position: 0.3, velocity: -0.2)
            )

            if !isOverdamped {
                var springValue: Double = 0
                var springVelocity: Double = 0
                var respringValue: Double = 0
                var respringVelocity: Double = 0
                for deltaTime in [0.0, 0.2, 0.4, 0.5] {
                    spring.update(value: &springValue, velocity: &springVelocity, target: 100.0, deltaTime: deltaTime)
                    respring.update(value: &respringValue, velocity: &respringVelocity, target: 100.0, deltaTime: deltaTime)
                    #expect(respringValue == springValue)
                    #expect(respringVelocity == springVelocity)
                }
            } else if !delay.isNaN {
                var respringValue: Double = 0
                var respringVelocity: Double = 12.5
                // Stepping with deltaTime <= delay leaves value and velocity unchanged.
                respring.update(value: &respringValue, velocity: &respringVelocity, target: 100.0, deltaTime: delay)
                #expect(respringValue == 0)
                #expect(respringVelocity == 12.5)

                // Stepping with deltaTime > delay advances by `deltaTime - delay`.
                let deltaTime = delay + 0.1
                respring.update(value: &respringValue, velocity: &respringVelocity, target: 100.0, deltaTime: deltaTime)
                #expect(respringValue == baseRespring.value(target: 100.0, initialVelocity: 12.5, time: deltaTime - delay))
                #expect(respringVelocity == baseRespring.velocity(target: 100.0, initialVelocity: 12.5, time: deltaTime - delay))
            }
        }
    }

    let s1 = Respring.Spring.smooth.delay(0.2)
    let s2 = Respring.Spring.smooth.delay(0.2)
    let s3 = Respring.Spring.smooth.delay(0.4)
    #expect(s1 == s2)
    #expect(s1 != s3)
    #expect(s1.hashValue == s2.hashValue)
}

@available(iOS 17.0, macOS 14.0, *)
@Test func preset() {
    #expect(Respring.Spring.smooth == SwiftUI.Spring.smooth)
    #expect(Respring.Spring.snappy == SwiftUI.Spring.snappy)
    #expect(Respring.Spring.bouncy == SwiftUI.Spring.bouncy)
}
