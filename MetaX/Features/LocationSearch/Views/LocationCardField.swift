//
//  LocationCardField.swift
//  MetaX
//
//  Created by Yuhan Chen on 2026/02/09.
//  Copyright © 2026 Yuhan Chen. All rights reserved.
//

import MapKit
import UIKit

final class LocationCardField: UIView, FieldToggleable, LocationFieldInteractable {
    var onToggleEnabled: ((Bool) -> Void)?
    var onTapLocationField: (() -> Void)?

    private let showsToggle: Bool
    private var isFieldEnabled = true
    private var toggleHeader: ToggleHeaderView?

    let label: UILabel = {
        let l = UILabel()
        l.font = Theme.Typography.footnote
        l.textColor = .secondaryLabel
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    let button: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = Theme.Colors.tagBackground
        btn.layer.borderWidth = 1.0
        btn.layer.borderColor = Theme.Colors.border.cgColor
        btn.layer.cornerRadius = 0
        btn.clipsToBounds = true
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let mapView: MKMapView = {
        let map = MKMapView()
        map.isUserInteractionEnabled = false
        map.layer.cornerRadius = 0
        map.clipsToBounds = true
        map.translatesAutoresizingMaskIntoConstraints = false
        map.isHidden = true
        return map
    }()

    private let contentLabel: UILabel = {
        let l = UILabel()
        l.text = String(localized: .viewLocationSearchPlaceholder)
        l.font = Theme.Typography.bodyMedium
        l.textColor = Theme.Colors.text.withAlphaComponent(0.4)
        l.numberOfLines = 1
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let midDivider: UIView = {
        let v = UIView()
        v.backgroundColor = Theme.Colors.border.withAlphaComponent(0.3)
        v.translatesAutoresizingMaskIntoConstraints = false
        v.isHidden = true
        return v
    }()

    private var mapHeightConstraint: NSLayoutConstraint?
    private var dividerHeightConstraint: NSLayoutConstraint?

    init(label: String, showsToggle: Bool = false) {
        self.showsToggle = showsToggle
        super.init(frame: .zero)
        self.label.text = label

        let headerAnchor: UIView
        if showsToggle {
            let header = ToggleHeaderView.make(text: label) { [weak self] isEnabled in
                guard let self else { return }
                isFieldEnabled = isEnabled
                applyFieldEnabledState()
                onToggleEnabled?(isEnabled)
            }
            toggleHeader = header
            addSubview(header)
            headerAnchor = header
        } else {
            addSubview(self.label)
            headerAnchor = self.label
        }
        addSubview(button)
        button.addTarget(self, action: #selector(handleTap), for: .touchUpInside)

        midDivider.isUserInteractionEnabled = false

        let textContainer = UIView()
        textContainer.isUserInteractionEnabled = false
        textContainer.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(textContainer)
        textContainer.addSubview(contentLabel)
        button.addSubview(midDivider)
        button.addSubview(mapView)

        let mapHeight = mapView.heightAnchor.constraint(equalToConstant: 0)
        let dividerHeight = midDivider.heightAnchor.constraint(equalToConstant: 0)
        mapHeightConstraint = mapHeight
        dividerHeightConstraint = dividerHeight

        NSLayoutConstraint.activate([
            headerAnchor.topAnchor.constraint(equalTo: topAnchor),
            headerAnchor.leadingAnchor.constraint(equalTo: leadingAnchor),
            headerAnchor.trailingAnchor.constraint(equalTo: trailingAnchor),

            button.topAnchor.constraint(equalTo: headerAnchor.bottomAnchor, constant: 6),
            button.leadingAnchor.constraint(equalTo: leadingAnchor),
            button.trailingAnchor.constraint(equalTo: trailingAnchor),
            button.bottomAnchor.constraint(equalTo: bottomAnchor),

            textContainer.topAnchor.constraint(equalTo: button.topAnchor),
            textContainer.leadingAnchor.constraint(equalTo: button.leadingAnchor),
            textContainer.trailingAnchor.constraint(equalTo: button.trailingAnchor),
            textContainer.heightAnchor.constraint(greaterThanOrEqualToConstant: 50),
            contentLabel.leadingAnchor.constraint(equalTo: textContainer.leadingAnchor, constant: 12),
            contentLabel.trailingAnchor.constraint(equalTo: textContainer.trailingAnchor, constant: -12),
            contentLabel.centerYAnchor.constraint(equalTo: textContainer.centerYAnchor),
            contentLabel.topAnchor.constraint(greaterThanOrEqualTo: textContainer.topAnchor, constant: 12),
            contentLabel.bottomAnchor.constraint(lessThanOrEqualTo: textContainer.bottomAnchor, constant: -12),

            midDivider.topAnchor.constraint(equalTo: textContainer.bottomAnchor),
            midDivider.leadingAnchor.constraint(equalTo: button.leadingAnchor),
            midDivider.trailingAnchor.constraint(equalTo: button.trailingAnchor),
            dividerHeight,

            mapView.topAnchor.constraint(equalTo: midDivider.bottomAnchor),
            mapView.leadingAnchor.constraint(equalTo: button.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: button.trailingAnchor),
            mapView.bottomAnchor.constraint(equalTo: button.bottomAnchor),
            mapHeight,
        ])

        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: LocationCardField, _: UITraitCollection) in
            self.button.layer.borderColor = Theme.Colors.border.cgColor
            self.midDivider.backgroundColor = Theme.Colors.border.withAlphaComponent(0.3)
        }

        setFieldEnabled(!showsToggle)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError()
    }

    func setLocation(_ location: CLLocation?, title: String?) {
        if let loc = location {
            let region = MKCoordinateRegion(center: loc.coordinate, latitudinalMeters: 1000, longitudinalMeters: 1000)
            mapView.setRegion(region, animated: false)
            mapView.isHidden = false
            midDivider.isHidden = false

            contentLabel.numberOfLines = 0
            mapHeightConstraint?.constant = 120
            dividerHeightConstraint?.constant = 1

            mapView.removeAnnotations(mapView.annotations)
            let annotation = MKPointAnnotation()
            annotation.coordinate = loc.coordinate
            mapView.addAnnotation(annotation)

            if let title, !title.isEmpty {
                contentLabel.text = title
                contentLabel.textColor = Theme.Colors.text
            } else {
                contentLabel.text = String(format: "%.4f, %.4f", loc.coordinate.latitude, loc.coordinate.longitude)
                contentLabel.textColor = Theme.Colors.text
            }
        } else {
            mapView.isHidden = true
            midDivider.isHidden = true
            contentLabel.numberOfLines = 1
            contentLabel.text = String(localized: .viewLocationSearchPlaceholder)
            contentLabel.textColor = Theme.Colors.text.withAlphaComponent(0.4)
            mapHeightConstraint?.constant = 0
            dividerHeightConstraint?.constant = 0
        }
    }

    func setFieldEnabled(_ enabled: Bool) {
        isFieldEnabled = enabled
        toggleHeader?.setEnabled(enabled)
        applyFieldEnabledState()
    }

    @objc private func handleTap() {
        onTapLocationField?()
    }

    private func applyFieldEnabledState() {
        button.isUserInteractionEnabled = isFieldEnabled
        button.alpha = isFieldEnabled || !showsToggle ? 1.0 : 0.6
        label.alpha = isFieldEnabled || !showsToggle ? 1.0 : 0.6
    }
}
