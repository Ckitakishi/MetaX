//
//  SaveOptionsViewController.swift
//  MetaX
//
//  Created by Yuhan Chen on 2026/02/12.
//  Copyright © 2026 Yuhan Chen. All rights reserved.
//

import UIKit

@MainActor
final class SaveOptionsViewController: UIViewController, ViewModelObserving, UIAdaptivePresentationControllerDelegate {
    var onSelect: ((SaveWorkflowMode) -> Void)?
    var onCancel: (() -> Void)?

    private let viewModel: SaveOptionsViewModel
    private var didSelectOption = false
    private let scrollView = UIScrollView()
    private var lastLayoutWidth: CGFloat = 0

    init(batchMode: Bool = false) {
        viewModel = SaveOptionsViewModel(batchMode: batchMode)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private let containerStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    /// Let this compact chooser use the full horizontal space on Duo.
    @available(iOS 27.1, *)
    override var preferredVerticalBarBehavior: UIVerticalBarBehavior { .disabled }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Let the sheet own vertical drags unless its content actually overflows.
        let needsScrolling = scrollView.contentSize.height > scrollView.bounds.height + 0.5
        if scrollView.isScrollEnabled != needsScrolling {
            scrollView.isScrollEnabled = needsScrolling
        }
        guard !isBeingDismissed else { return }
        let width = view.safeAreaLayoutGuide.layoutFrame.width
        guard width > 0, abs(width - lastLayoutWidth) > 0.5 else { return }
        lastLayoutWidth = width
        Task { @MainActor [weak self] in
            guard let self, !isBeingDismissed else { return }
            sheetPresentationController?.invalidateDetents()
        }
    }

    private var fittingContentSize: CGSize? {
        let safeWidth = view.safeAreaLayoutGuide.layoutFrame.width
        let containerWidth = safeWidth > 0 ? safeWidth : view.bounds.width
        let width = containerWidth - 32
        guard width > 0 else { return nil }
        let contentHeight = containerStack.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        ).height
        return CGSize(width: width, height: ceil(contentHeight) + 48 + 20)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        presentationController?.delegate = self
    }

    private func setupUI() {
        view.backgroundColor = Theme.Colors.sheetBackground
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(scrollView)
        scrollView.addSubview(containerStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            containerStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 48),
            containerStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 16),
            containerStack.trailingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.trailingAnchor,
                constant: -16
            ),
            containerStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            containerStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -32),
        ])

        if let sheet = sheetPresentationController {
            sheet.detents = [
                .custom { [weak self] context in
                    guard let self else { return nil }
                    let height = fittingContentSize?.height ?? 256
                    // UIKit adds the bottom safe area to the resolved detent.
                    return min(context.maximumDetentValue, height)
                },
            ]
            sheet.prefersGrabberVisible = true
            sheet.prefersEdgeAttachedInCompactHeight = true
            if #unavailable(iOS 26.0) {
                sheet.preferredCornerRadius = 20
            }
        }

        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (
            self: SaveOptionsViewController,
            _: UITraitCollection
        ) in
            self.sheetPresentationController?.invalidateDetents()
        }
    }

    private func setupBindings() {
        viewModel.onSelect = { [weak self] mode in
            self?.didSelectOption = true
            self?.dismiss(animated: true) {
                self?.onSelect?(mode)
            }
        }

        observe(viewModel: viewModel, property: { $0.options }) { [weak self] options in
            self?.renderOptions(options)
        }
    }

    private func renderOptions(_ options: [SaveOptionsViewModel.Option]) {
        let isTransition = !containerStack.arrangedSubviews.isEmpty

        if isTransition {
            UIView.transition(with: containerStack, duration: 0.2, options: .transitionCrossDissolve) {
                self.applyOptions(options)
            }
        } else {
            applyOptions(options)
        }
    }

    private func applyOptions(_ options: [SaveOptionsViewModel.Option]) {
        containerStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for option in options {
            containerStack.addArrangedSubview(OptionCardView(option: option))
        }
        sheetPresentationController?.invalidateDetents()
    }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        if !didSelectOption {
            onCancel?()
        }
    }

}

// MARK: - Option Card View

private final class OptionCardView: UIView {

    private let action: (@MainActor @Sendable () -> Void)?

    private let iconBgView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 20
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.font = Theme.Typography.headline
        l.textColor = Theme.Colors.text
        l.numberOfLines = 0
        return l
    }()

    private let descLabel: UILabel = {
        let l = UILabel()
        l.font = Theme.Typography.hint
        l.textColor = .secondaryLabel
        l.numberOfLines = 0
        return l
    }()

    init(option: SaveOptionsViewModel.Option) {
        action = option.action
        super.init(frame: .zero)

        backgroundColor = Theme.Colors.sheetBackground
        layer.cornerRadius = Theme.Layout.cardCornerRadius
        Theme.Shadows.applyCardBorder(to: layer)

        titleLabel.text = option.title
        descLabel.text = option.description
        iconImageView.image = UIImage(systemName: option.icon)

        if option.isEnabled {
            iconImageView.tintColor = option.color
            iconBgView.backgroundColor = option.color.withAlphaComponent(0.12)
            addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
        } else {
            alpha = 0.45
            iconImageView.tintColor = .secondaryLabel
            iconBgView.backgroundColor = UIColor.secondarySystemFill
        }

        let textStack = UIStackView(arrangedSubviews: [titleLabel, descLabel])
        textStack.axis = .vertical
        textStack.spacing = 2
        textStack.translatesAutoresizingMaskIntoConstraints = false

        addSubview(iconBgView)
        iconBgView.addSubview(iconImageView)
        addSubview(textStack)

        NSLayoutConstraint.activate([
            iconBgView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            iconBgView.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconBgView.widthAnchor.constraint(equalToConstant: 40),
            iconBgView.heightAnchor.constraint(equalToConstant: 40),

            iconImageView.centerXAnchor.constraint(equalTo: iconBgView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconBgView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 22),
            iconImageView.heightAnchor.constraint(equalToConstant: 22),

            textStack.leadingAnchor.constraint(equalTo: iconBgView.trailingAnchor, constant: 14),
            textStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            textStack.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            textStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14),
        ])

        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: OptionCardView, _: UITraitCollection) in
            Theme.Shadows.updateLayerColors(for: self.layer)
            self.iconBgView.layer.borderColor = Theme.Colors.border.cgColor
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError()
    }

    @objc private func handleTap() {
        UIView.animate(withDuration: Theme.Animation.pressEffect, animations: { [weak self] in
            guard let self else { return }
            transform = CGAffineTransform(
                translationX: Theme.Shadows.pressedTranslation,
                y: Theme.Shadows.pressedTranslation
            )
        }) { [weak self] _ in
            UIView.animate(withDuration: Theme.Animation.pressEffect) { [weak self] in
                self?.transform = .identity
            }
            self?.action?()
        }
    }
}
