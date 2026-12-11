//
//  LocationSearchViewController.swift
//  MetaX
//
//  Created by Ckitakishi on 2018/04/11.
//  Copyright © 2018 Yuhan Chen. All rights reserved.
//

import MapKit
import UIKit

@MainActor
class LocationSearchViewController: UIViewController, ViewModelObserving, UITextFieldDelegate {

    // MARK: - ViewModel

    private let viewModel: LocationSearchViewModel

    // MARK: - UI Components

    private let searchBarContainer: UIView = {
        let view = UIView()
        view.backgroundColor = Theme.Colors.mainBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let searchTextField: UITextField = {
        let tf = UITextField()
        tf.backgroundColor = Theme.Colors.tagBackground
        tf.layer.borderWidth = 1
        tf.layer.borderColor = Theme.Colors.border.cgColor
        tf.layer.cornerRadius = 0
        tf.font = Theme.Typography.bodyMedium
        tf.placeholder = String(localized: .searchAddress)
        tf.autocorrectionType = .no
        tf.returnKeyType = .search
        tf.clearButtonMode = .whileEditing

        // Left padding with icon
        let iconView = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        iconView.tintColor = .secondaryLabel
        iconView.contentMode = .center
        let padding = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 44))
        iconView.frame = CGRect(x: 10, y: 0, width: 24, height: 44)
        padding.addSubview(iconView)
        tf.leftView = padding
        tf.leftViewMode = .always

        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .grouped)
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.showsVerticalScrollIndicator = false
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()

    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = String(localized: .searchEmptyHint)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = Theme.Typography.bodyMedium
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()

    var onSelect: ((LocationModel) -> Void)?
    var onCancel: (() -> Void)?

    // MARK: - Initialization

    init(viewModel: LocationSearchViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
    }

    private func setupUI() {
        title = String(localized: .searchLocation)
        view.backgroundColor = Theme.Colors.mainBackground

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancel)
        )

        view.addSubview(searchBarContainer)
        searchBarContainer.addSubview(searchTextField)
        view.addSubview(tableView)
        view.addSubview(emptyStateLabel)

        searchTextField.delegate = self
        searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)

        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(
            LocationTableViewCell.self,
            forCellReuseIdentifier: String(describing: LocationTableViewCell.self)
        )
        tableView.keyboardDismissMode = .onDrag

        NSLayoutConstraint.activate([
            searchBarContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBarContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBarContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            searchBarContainer.heightAnchor.constraint(equalToConstant: 64),

            searchTextField.topAnchor.constraint(equalTo: searchBarContainer.topAnchor, constant: 10),
            searchTextField.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            searchTextField.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            searchTextField.bottomAnchor.constraint(equalTo: searchBarContainer.bottomAnchor, constant: -10),

            tableView.topAnchor.constraint(equalTo: searchBarContainer.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),

            emptyStateLabel.centerYAnchor.constraint(equalTo: tableView.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 40),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -40),
        ])

        // Auto-focus search bar
        searchTextField.becomeFirstResponder()

        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (
            self: LocationSearchViewController,
            _: UITraitCollection
        ) in
            self.searchTextField.layer.borderColor = Theme.Colors.border.cgColor
        }
    }

    // MARK: - Bindings

    private func setupBindings() {
        observe(viewModel: viewModel, property: { $0.sections }) { [weak self] _ in
            self?.tableView.reloadData()
        }

        observe(viewModel: viewModel, property: { $0.isEmpty }) { [weak self] isEmpty in
            self?.emptyStateLabel.isHidden = !isEmpty
        }

        viewModel.onError = { error in
            HUD.showError(with: error.localizedDescription)
        }
    }

    // MARK: - Actions

    @objc private func cancel() {
        viewModel.cancelSearch()
        dismiss(animated: true) { [weak self] in
            self?.onCancel?()
        }
    }

    @objc private func searchTextChanged() {
        viewModel.searchText = searchTextField.text ?? ""
    }

    // MARK: - UITextFieldDelegate

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - UITableViewDataSource

extension LocationSearchViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        viewModel.sections.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        viewModel.sections[section].title
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.sections[section].rows.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: String(describing: LocationTableViewCell.self),
            for: indexPath
        ) as? LocationTableViewCell,
            let row = viewModel.sections[safe: indexPath.section]?.rows[safe: indexPath.row] else {
            return UITableViewCell()
        }

        switch row {
        case let .history(item):
            cell.cellDataSource = LocationModel(title: item.title, subtitle: item.subtitle)
        case let .result(result):
            cell.cellDataSource = LocationModel(title: result.title, subtitle: result.subtitle)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        guard let row = viewModel.sections[safe: indexPath.section]?.rows[safe: indexPath.row] else { return false }
        if case .history = row { return true }
        return false
    }

    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        if editingStyle == .delete {
            viewModel.deleteHistory(at: indexPath.row)
        }
    }
}

// MARK: - UITableViewDelegate

extension LocationSearchViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        view.isUserInteractionEnabled = false
        HUD.showProcessing(with: String(localized: .viewProcessing))
        Task {
            let model = await viewModel.selectItem(at: indexPath)
            HUD.dismiss()
            view.isUserInteractionEnabled = true

            if let model {
                dismiss(animated: true) {
                    self.onSelect?(model)
                }
            }
        }
    }
}
