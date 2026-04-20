//
//  HorseHQTests.swift
//  HorseHQTests
//
//  Created by Bryan on 1/5/26.
//

import Foundation
import Testing
@testable import HorseHQ

struct HorseHQTests {
    @MainActor
    @Test func adPolicyRequiresOnboardingAndWarmSession() async throws {
        let policy = AdPolicy(onboardingCompleted: false)
        #expect(policy.allowsBanner(sessionDuration: 45) == false)
        #expect(
            policy.allowsInterstitial(
                sessionDuration: 120,
                isReturningUser: true,
                lastInterstitialAt: nil
            ) == false
        )
    }

    @MainActor
    @Test func adPolicyAllowsInterstitialAfterCooldown() async throws {
        let now = Date()
        let policy = AdPolicy(onboardingCompleted: true)

        #expect(policy.allowsBanner(sessionDuration: 31))
        #expect(
            policy.allowsInterstitial(
                sessionDuration: 90,
                isReturningUser: true,
                lastInterstitialAt: now.addingTimeInterval(-151),
                now: now
            )
        )
        #expect(
            policy.allowsInterstitial(
                sessionDuration: 90,
                isReturningUser: true,
                lastInterstitialAt: now.addingTimeInterval(-60),
                now: now
            ) == false
        )
    }

}
