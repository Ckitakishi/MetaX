//
//  AuthLockView.swift
//  MetaX
//
//  Created by Ckitakishi on 2018/04/19.
//  Copyright © 2018 Yuhan Chen. All rights reserved.
//

import UIKit

@MainActor
protocol AuthLockViewDelegate: AnyObject {
    func toSetting()
}

/// A view shown when access to the photo library is denied.
final class AuthLockView: UIView {

    // MARK: - UI Components

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = Theme.Typography.title
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = Theme.Typography.callout
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let buttonContainer = UIView()

    private let shadowView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let actionButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 24, bottom: 10, trailing: 24)
        config.baseForegroundColor = .label
        config.background.backgroundColor = Theme.Colors.tagBackground
        config.background.cornerRadius = 0
        config.cornerStyle = .fixed
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            var a = attrs
            a.font = Theme.Typography.indexMono
            return a
        }
        let button = UIButton(configuration: config)
        button.layer.cornerRadius = 0
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    // MARK: - Properties

    weak var delegate: AuthLockViewDelegate?

    var title: String = "Denied." {
        didSet { titleLabel.text = title }
    }

    var detail: String = "" {
        didSet { descriptionLabel.text = detail }
    }

    var buttonTitle: String = "Setting" {
        didSet { actionButton.configuration?.title = buttonTitle }
    }

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UI Setup

    private func setupUI() {
        backgroundColor = Theme.Colors.mainBackground

        let stack = UIStackView(arrangedSubviews: [titleLabel, descriptionLabel, buttonContainer])
        stack.axis = .vertical
        stack.spacing = Theme.Layout.stackSpacing
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.contentInsetAdjustmentBehavior = .never
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stack)
        buttonContainer.addSubview(actionButton)

        shadowView.backgroundColor = Theme.Colors.accent
        buttonContainer.insertSubview(shadowView, belowSubview: actionButton)

        Theme.Shadows.applyCardBorder(to: actionButton.layer)
        Theme.Shadows.applyCardBorder(to: shadowView.layer)

        let offset = Theme.Shadows.layerOffset
        let preferredHeight = contentView.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor)
        preferredHeight.priority = .defaultLow
        actionButton.titleLabel?.numberOfLines = 0
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            preferredHeight,
            stack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stack.topAnchor.constraint(greaterThanOrEqualTo: contentView.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: Theme.Layout.horizontalMargin * 2
            ),
            stack.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -Theme.Layout.horizontalMargin * 2
            ),
            buttonContainer.widthAnchor.constraint(lessThanOrEqualTo: stack.widthAnchor),
            actionButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),

            actionButton.topAnchor.constraint(equalTo: buttonContainer.topAnchor),
            actionButton.leadingAnchor.constraint(equalTo: buttonContainer.leadingAnchor),
            actionButton.trailingAnchor.constraint(equalTo: buttonContainer.trailingAnchor, constant: -offset),
            actionButton.bottomAnchor.constraint(equalTo: buttonContainer.bottomAnchor, constant: -offset),

            shadowView.topAnchor.constraint(equalTo: actionButton.topAnchor, constant: offset),
            shadowView.leadingAnchor.constraint(equalTo: actionButton.leadingAnchor, constant: offset),
            shadowView.trailingAnchor.constraint(equalTo: buttonContainer.trailingAnchor),
            shadowView.bottomAnchor.constraint(equalTo: buttonContainer.bottomAnchor),
        ])

        actionButton.addTarget(self, action: #selector(goToAction), for: .touchUpInside)

        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: AuthLockView, _) in
            Theme.Shadows.updateLayerColors(for: self.actionButton.layer)
            Theme.Shadows.updateLayerColors(for: self.shadowView.layer)
        }
    }

    // MARK: - Actions

    @objc private func goToAction() {
        delegate?.toSetting()
    }
}
