//
//  SettingsTableViewCell.swift
//  MetaX
//
//  Created by Yuhan Chen on 2026/02/15.
//

import UIKit

@MainActor
class SettingsTableViewCell: UITableViewCell {

    // MARK: - UI Components

    private let neoContainer = NeoBrutalistContainerView()

    private let iconBgView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4
        view.layer.borderWidth = 0.5
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.preferredSymbolConfiguration = .init(pointSize: 14, weight: .regular)
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = Theme.Typography.bodyMedium
        label.textColor = Theme.Colors.text
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = Theme.Typography.footnote
        label.textColor = .secondaryLabel
        label.textAlignment = .right
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let chevronImageView: UIImageView = {
        let iv = UIImageView()
        iv.tintColor = .tertiaryLabel
        iv.contentMode = .scaleAspectFit
        iv.preferredSymbolConfiguration = .init(pointSize: 12, weight: .bold)
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    // MARK: - Constraints

    private lazy var labelsStack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
    private var labelsTrailingConstraint: NSLayoutConstraint?
    private var labelsChevronConstraint: NSLayoutConstraint?

    // MARK: - Initialization

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Configuration

    func configure(with item: SettingsItem) {
        titleLabel.text = item.title
        valueLabel.text = item.value
        valueLabel.isHidden = (item.value == nil)

        iconImageView.image = UIImage(systemName: item.icon)
        iconImageView.tintColor = item.iconColor
        iconBgView.backgroundColor = item.iconColor.withAlphaComponent(0.12)
        iconBgView.layer.borderColor = item.iconColor.withAlphaComponent(0.2).cgColor

        if item.type == .version {
            chevronImageView.isHidden = true
            labelsChevronConstraint?.isActive = false
            labelsTrailingConstraint?.isActive = true
        } else {
            chevronImageView.isHidden = false
            let iconName = item.isExternal ? "arrow.up.forward.app" : "chevron.right"
            chevronImageView.image = UIImage(systemName: iconName)
            labelsTrailingConstraint?.isActive = false
            labelsChevronConstraint?.isActive = true
        }
    }

    private func updateAxisForContentSize() {
        let isAccessibility = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
        labelsStack.axis = isAccessibility ? .vertical : .horizontal
        labelsStack.spacing = isAccessibility ? 4 : 12
        valueLabel.numberOfLines = isAccessibility ? 0 : 1
        valueLabel.textAlignment = isAccessibility ? .natural : .right
    }

    func applyCardBorders(isFirst: Bool, isLast: Bool) {
        neoContainer.updateBorders(isFirst: isFirst, isLast: isLast)
    }

    // MARK: - UI Setup

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear

        neoContainer.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(neoContainer)

        let targetView = neoContainer.contentView
        labelsStack.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        valueLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        valueLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        valueLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        for item in [iconBgView, labelsStack, chevronImageView] {
            targetView.addSubview(item)
        }
        iconBgView.addSubview(iconImageView)

        labelsTrailingConstraint = labelsStack.trailingAnchor.constraint(
            equalTo: targetView.trailingAnchor,
            constant: -17
        )
        labelsChevronConstraint = labelsStack.trailingAnchor.constraint(
            equalTo: chevronImageView.leadingAnchor,
            constant: -8
        )

        NSLayoutConstraint.activate([
            neoContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            neoContainer.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: Theme.Layout.standardPadding
            ),
            neoContainer.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -Theme.Layout.standardPadding
            ),
            neoContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            iconBgView.leadingAnchor.constraint(equalTo: targetView.leadingAnchor, constant: 17),
            iconBgView.centerYAnchor.constraint(equalTo: targetView.centerYAnchor),
            iconBgView.widthAnchor.constraint(equalToConstant: 32),
            iconBgView.heightAnchor.constraint(equalToConstant: 32),

            iconImageView.centerXAnchor.constraint(equalTo: iconBgView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconBgView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 18),
            iconImageView.heightAnchor.constraint(equalToConstant: 18),

            labelsStack.leadingAnchor.constraint(equalTo: iconBgView.trailingAnchor, constant: 12),
            labelsStack.centerYAnchor.constraint(equalTo: targetView.centerYAnchor),
            labelsStack.topAnchor.constraint(greaterThanOrEqualTo: targetView.topAnchor, constant: 12),
            labelsStack.bottomAnchor.constraint(lessThanOrEqualTo: targetView.bottomAnchor, constant: -12),

            chevronImageView.trailingAnchor.constraint(equalTo: targetView.trailingAnchor, constant: -17),
            chevronImageView.centerYAnchor.constraint(equalTo: targetView.centerYAnchor),
            chevronImageView.widthAnchor.constraint(equalToConstant: 12),

            targetView.heightAnchor.constraint(greaterThanOrEqualToConstant: 56),
        ])

        updateAxisForContentSize()
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (
            cell: SettingsTableViewCell,
            _: UITraitCollection
        ) in
            cell.updateAxisForContentSize()
        }
    }
}
