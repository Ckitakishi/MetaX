//
//  ViewLayoutTests.swift
//  MetaXTests
//

@testable import MetaX
import Testing
import UIKit

@Suite("View Layout & Interaction Tests")
@MainActor
struct ViewLayoutTests {

    @Test("DetailSectionHeaderView preserves minimum height and expands for wrapped titles")
    func sectionHeaderSizing() {
        let header = DetailSectionHeaderView()
        header.headerTitle = "CAMERA"
        let singleLineSize = header.systemLayoutSizeFitting(
            CGSize(width: 240, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        #expect(abs(singleLineSize.height - Theme.Layout.sectionHeaderHeight) < 1.0)

        header.headerTitle = "VERY LONG LOCALIZED SECTION HEADER TITLE"
        let wrappedSize = header.systemLayoutSizeFitting(
            CGSize(width: 200, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        #expect(wrappedSize.height > Theme.Layout.sectionHeaderHeight)
    }

    @Test("LocationCardField hit-testing forwards taps to button")
    func locationCardFieldHitTesting() {
        let field = LocationCardField(label: "Location")
        field.frame = CGRect(x: 0, y: 0, width: 320, height: 120)
        field.setNeedsLayout()
        field.layoutIfNeeded()

        let tapPoint = CGPoint(x: field.button.frame.midX, y: field.button.frame.midY)
        let hitView = field.hitTest(tapPoint, with: nil)
        #expect(hitView === field.button)

        var tapped = false
        field.onTapLocationField = { tapped = true }
        field.button.sendActions(for: .touchUpInside)
        #expect(tapped == true)
    }

    @Test("SaveOptionsViewController enables scrolling only when content overflows")
    func saveOptionsScrollingBehavior() throws {
        let vc = SaveOptionsViewController(batchMode: false)
        vc.loadViewIfNeeded()

        vc.view.frame = CGRect(x: 0, y: 0, width: 320, height: 600)
        vc.view.setNeedsLayout()
        vc.view.layoutIfNeeded()
        let scrollView = try #require(vc.view.subviews.first { $0 is UIScrollView } as? UIScrollView)
        #expect(scrollView.isScrollEnabled == false)

        vc.view.frame = CGRect(x: 0, y: 0, width: 320, height: 140)
        vc.view.setNeedsLayout()
        vc.view.layoutIfNeeded()
        #expect(scrollView.isScrollEnabled == true)
    }
}
