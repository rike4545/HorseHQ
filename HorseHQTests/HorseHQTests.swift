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
    @Test func bannerWaitsForOnboardingAndWarmSession() async throws {
        #expect(AdPolicy(onboardingCompleted: false).allowsBanner(sessionDuration: 45) == false)
        #expect(AdPolicy(onboardingCompleted: true).allowsBanner(sessionDuration: 29) == false)
        #expect(AdPolicy(onboardingCompleted: true).allowsBanner(sessionDuration: 31))
    }
}
