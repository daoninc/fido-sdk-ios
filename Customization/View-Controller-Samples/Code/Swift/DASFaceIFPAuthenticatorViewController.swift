//
//  DASFaceIFPAuthenticatorViewController.swift
//  DaonAuthenticatorSDK
//
//  Copyright © 2024 Daon. All rights reserved.
//

import DaonFIDOSDK
import DaonAuthenticatorFaceIFP
import DaonFaceSDK

// View Controller for collecting a face image.
//
// Demonstrates default and custom view options. Set useCustomView = false to use standard capture mode.

@objc(DASFaceIFPAuthenticatorViewController)
class DASFaceIFPAuthenticatorViewController: DASAuthenticatorViewControllerBase {
            
    // A DASFaceCapture object used for capturing a photo for registering or authenticating
    var capture: DASFaceCapture?
    
    var useCustomView: Bool = true
    var isRegistration: Bool = false
    private let trueDepthAssessmentEnabled = false
    
    override init(nibName nibNameOrNil: String?,
                  bundle nibBundleOrNil: Bundle?,
                  context authenticatorContext: DASAuthenticatorContext?) {
        
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil, context: authenticatorContext)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.title = "\(singleAuthenticatorContext?.authenticatorInfo?.authenticatorName ?? "Face") (Swift)"
    }
    
    @IBAction func startCaptureButtonClicked(_ sender: UIButton?) {
                
        isRegistration = singleAuthenticatorContext?.isRegistration ?? true;

        // Use the device model so iPhone Duo gets the same style folded or unfolded.
        #if targetEnvironment(simulator)
        let modelIdentifier = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"]
        #else
        let modelIdentifier = DASUtils.devicePlatform()
        #endif
    
        // Configure the face controller
        capture = DASFaceCapture(context: singleAuthenticatorContext)
        capture?.delegate = self
        capture?.deviceUprightDetection = true
        capture?.medicalMaskDetection = false
        capture?.allowConfirmation = isRegistration ? true : false
        capture?.quality = .low
        capture?.captureMode = .manual
        capture?.messages = !useCustomView
        capture?.style = modelIdentifier == "iPhone19,4" ? .automatic : .fullScreen
        
        // if capture?.style != .fullScreen the true will disable drag to dismiss
//        capture?.modalInPresentation = false
                        
        capture?.enhancedDetection = isRegistration ? true : false
        capture?.assessmentDelay = 0.75
        capture?.trueDepthAssessment = trueDepthAssessmentEnabled
        capture?.trueDepthRequireIdentityMatch = false

        capture?.setParameters([
            kDFSConfigQualityThresholdEyesOpenKey: 0.65,
            kDFSConfigQualityThresholdEyeDistanceMaxRatioKey: 0.22
        ])
                        
        capture?.start(controller: self) {
            print("CAPTURE DONE")
        }
    }
            
    /*!
     Called when the authenticator UI should be reset due to the view controller being removed from its parent.
     Typically this happens when transitioning between authenticators in a multi-authenticator policy. Resetting ensures
     that when transitioning back to the authenticator that it is back in its default prepared state.
     */
    override func authenticatorShouldReset() {
        if capture == nil {
            super.authenticatorShouldReset()
        } else {
            capture?.cancel() {
                super.authenticatorShouldReset()
            }
        }
    }
    
    /*!
     Cancels the UI by stopping capture and telling the context which will dismiss the UI.
     */
    override func authenticatorIsCancelling() {
        
        if capture == nil {
            super.authenticatorIsCancelling()
        } else {
            capture?.cancel() {
                super.authenticatorIsCancelling()
            }
        }
    }
        
    func vibrate() {
        AudioServicesPlaySystemSound (kSystemSoundID_Vibrate);
    }

    // CUSTOM VIEW
    //
    // Custom view support code.
    //
    // Not used if custom view is not set.
    //
    // - customView()
    // - createButton()
    // - startButtonClicked()
    // - confirmButtonClicked()
    // - retryButtonClicked()
    //
    // Implements the DASFaceCaptureDelegate
        
    // Custom view buttons and labels
    
    var startButton: UIButton? = nil
    var retryButton: UIButton? = nil
    var confirmButton: UIButton? = nil
    var statusLabel: UILabel? = nil
    private var oval: OvalMaskView?
    var busyIndicator: UIActivityIndicatorView = UIActivityIndicatorView(style: .large)
    
    private func createCustomView(frame: CGRect) -> UIView {
        let customViewContainer = FaceCaptureOverlayView(frame: frame)
        customViewContainer.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        let oval = customViewContainer.oval
        self.oval = oval

        let statusLabel = UILabel()
        statusLabel.text = "Get ready to capture your face"
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 3
        statusLabel.lineBreakMode = .byWordWrapping
        statusLabel.textColor = .white
        statusLabel.layer.masksToBounds = true
        statusLabel.layer.cornerRadius = 8
        statusLabel.backgroundColor = .black.withAlphaComponent(0.5)
        statusLabel.isHidden = true
        self.statusLabel = statusLabel

        let startButton = createButton(title: "Start", color: .systemBlue)
        startButton.addTarget(self, action: #selector(startButtonClicked), for: .touchUpInside)
        self.startButton = startButton

        let retryButton = createButton(title: "Retry", color: .systemBlue)
        retryButton.addTarget(self, action: #selector(retryButtonClicked), for: .touchUpInside)
        retryButton.isHidden = true
        self.retryButton = retryButton

        let confirmButton = createButton(title: "Confirm", color: .systemGreen)
        confirmButton.addTarget(self, action: #selector(confirmButtonClicked), for: .touchUpInside)
        confirmButton.isHidden = true
        self.confirmButton = confirmButton

        let cancelButton = createButton(title: "X", color: .systemGray)
        cancelButton.addTarget(self, action: #selector(cancelButtonClicked), for: .touchUpInside)
        busyIndicator.color = .white

        let controlsPanel = customViewContainer.controlsPanel
        controlsPanel.backgroundColor = .black.withAlphaComponent(0.4)
        for view in [oval, controlsPanel, cancelButton] {
            view.translatesAutoresizingMaskIntoConstraints = false
            customViewContainer.addSubview(view)
        }

        let safeArea = customViewContainer.safeAreaLayoutGuide
        let controlsArea = controlsPanel.safeAreaLayoutGuide
        let controls: [UIView] = [busyIndicator, statusLabel, startButton, retryButton, confirmButton]
        for control in controls {
            control.translatesAutoresizingMaskIntoConstraints = false
            controlsPanel.addSubview(control)
        }

        let preferredButtonWidth = startButton.widthAnchor.constraint(equalToConstant: 140)
        preferredButtonWidth.priority = .defaultHigh

        NSLayoutConstraint.activate([
            oval.topAnchor.constraint(equalTo: customViewContainer.topAnchor),
            oval.leadingAnchor.constraint(equalTo: customViewContainer.leadingAnchor),
            oval.trailingAnchor.constraint(equalTo: customViewContainer.trailingAnchor),

            cancelButton.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
            cancelButton.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 12),
            cancelButton.widthAnchor.constraint(equalToConstant: 70),
            cancelButton.heightAnchor.constraint(equalToConstant: 40),

            startButton.centerXAnchor.constraint(equalTo: controlsArea.centerXAnchor),
            startButton.centerYAnchor.constraint(equalTo: controlsArea.centerYAnchor),
            startButton.heightAnchor.constraint(equalToConstant: 40),
            preferredButtonWidth,

            retryButton.widthAnchor.constraint(equalTo: startButton.widthAnchor),
            retryButton.heightAnchor.constraint(equalTo: startButton.heightAnchor),
            confirmButton.widthAnchor.constraint(equalTo: startButton.widthAnchor),
            confirmButton.heightAnchor.constraint(equalTo: startButton.heightAnchor),

            statusLabel.centerYAnchor.constraint(equalTo: controlsArea.centerYAnchor),
            statusLabel.heightAnchor.constraint(equalToConstant: 60),
            busyIndicator.centerXAnchor.constraint(equalTo: controlsArea.centerXAnchor),
            busyIndicator.centerYAnchor.constraint(equalTo: controlsArea.centerYAnchor)
        ])

        customViewContainer.footerConstraints = [
            oval.bottomAnchor.constraint(equalTo: controlsPanel.topAnchor),
            controlsPanel.topAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -96),
            controlsPanel.leadingAnchor.constraint(equalTo: customViewContainer.leadingAnchor),
            controlsPanel.trailingAnchor.constraint(equalTo: customViewContainer.trailingAnchor),
            controlsPanel.bottomAnchor.constraint(equalTo: customViewContainer.bottomAnchor),

            startButton.widthAnchor.constraint(lessThanOrEqualTo: controlsArea.widthAnchor, multiplier: 0.5, constant: -30),
            retryButton.leadingAnchor.constraint(equalTo: controlsArea.leadingAnchor, constant: 20),
            retryButton.centerYAnchor.constraint(equalTo: controlsArea.centerYAnchor),
            confirmButton.trailingAnchor.constraint(equalTo: controlsArea.trailingAnchor, constant: -20),
            confirmButton.centerYAnchor.constraint(equalTo: controlsArea.centerYAnchor),
            statusLabel.leadingAnchor.constraint(equalTo: controlsArea.leadingAnchor, constant: 50),
            statusLabel.trailingAnchor.constraint(equalTo: controlsArea.trailingAnchor, constant: -50)
        ]

        customViewContainer.sideConstraints = [
            oval.bottomAnchor.constraint(equalTo: customViewContainer.bottomAnchor),
            controlsPanel.topAnchor.constraint(equalTo: safeArea.topAnchor),
            controlsPanel.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            controlsPanel.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor),
            controlsPanel.widthAnchor.constraint(equalToConstant: FaceCaptureOverlayView.sideControlsWidth),

            startButton.widthAnchor.constraint(lessThanOrEqualTo: controlsArea.widthAnchor, constant: -24),
            confirmButton.centerXAnchor.constraint(equalTo: controlsArea.centerXAnchor),
            confirmButton.centerYAnchor.constraint(equalTo: controlsArea.centerYAnchor, constant: -26),
            retryButton.centerXAnchor.constraint(equalTo: controlsArea.centerXAnchor),
            retryButton.centerYAnchor.constraint(equalTo: controlsArea.centerYAnchor, constant: 26),
            statusLabel.leadingAnchor.constraint(equalTo: controlsArea.leadingAnchor, constant: 12),
            statusLabel.trailingAnchor.constraint(equalTo: controlsArea.trailingAnchor, constant: -12)
        ]
        NSLayoutConstraint.activate(customViewContainer.footerConstraints)

        return customViewContainer
    }
    
    private func createButton(title: String, color: UIColor) -> UIButton {
        
        let button = UIButton()
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .black.withAlphaComponent(0.5)
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.layer.borderWidth = 1
        button.layer.borderColor = color.cgColor
        
        return button
    }
        
    @IBAction func startButtonClicked() {
        debugPrint("Custom start button was clicked.")
                
        startButton?.isHidden = true
        statusLabel?.isHidden = false
        
        capture?.reset()
    }
    
    @IBAction func confirmButtonClicked() {
        debugPrint("Custom confirm button was clicked.")
                                    
        self.busyIndicator.startAnimating()
        self.retryButton?.isHidden = true
        self.confirmButton?.isHidden = true
        
        capture?.submit()
    }
    
    @IBAction func retryButtonClicked() {
        debugPrint("Custom retry button was clicked.")
                
        self.retryButton?.isHidden = true
        self.confirmButton?.isHidden = true
        self.statusLabel?.isHidden = false
        self.statusLabel?.text = "Get ready to capture your face again"
        
        capture?.reset()
    }
    
    @IBAction func cancelButtonClicked() {
        debugPrint("Custom cancel button was clicked.")
        
        capture?.cancel() {
            self.singleAuthenticatorContext?.completeCapture(error: .cancelled)
        }
    }
}

private final class FaceCaptureOverlayView: UIView {

    static let sideControlsWidth: CGFloat = 160

    let oval = OvalMaskView()
    let controlsPanel = UIView()
    var footerConstraints: [NSLayoutConstraint] = []
    var sideConstraints: [NSLayoutConstraint] = []
    private var usesSideControls = false

    override func didMoveToSuperview() {
        super.didMoveToSuperview()

        // The camera SDK can attach the overlay after the sheet has already resized.
        if let superview = superview {
            frame = superview.bounds
        }
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        setNeedsLayout()
    }

    override func layoutSubviews() {
        let size = bounds.inset(by: safeAreaInsets).size
        let guideWidth = size.height * OvalMaskView.widthToHeightRatio
        // Use side controls only when the guide can stay centered at full height.
        let showSideControls = size.width > size.height && size.width >= guideWidth + 2 * Self.sideControlsWidth
        if showSideControls != usesSideControls {
            NSLayoutConstraint.deactivate(usesSideControls ? sideConstraints : footerConstraints)
            NSLayoutConstraint.activate(showSideControls ? sideConstraints : footerConstraints)
            usesSideControls = showSideControls
            oval.fillsAvailableHeight = showSideControls
            controlsPanel.backgroundColor = showSideControls ? .clear : .black.withAlphaComponent(0.4)
        }

        super.layoutSubviews()
    }
}

final class OvalMaskView: UIView {

    static let widthToHeightRatio: CGFloat = 3.0 / 4.0

    private let ovalLayer = CAShapeLayer()
    private let maskLayer = CAShapeLayer()
    fileprivate var fillsAvailableHeight = false {
        didSet { setNeedsLayout() }
    }

    var color: UIColor = .white {
        didSet {
            if color != oldValue {
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                ovalLayer.strokeColor = color.withAlphaComponent(0.8).cgColor
                CATransaction.commit()
            }
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayers()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureLayers()
    }

    private func configureLayers() {
        backgroundColor = .clear
        isOpaque = false

        maskLayer.fillRule = .evenOdd
        maskLayer.fillColor = UIColor.black.withAlphaComponent(0.4).cgColor
        ovalLayer.fillColor = UIColor.clear.cgColor
        ovalLayer.strokeColor = color.withAlphaComponent(0.8).cgColor
        ovalLayer.lineWidth = 5

        layer.addSublayer(maskLayer)
        layer.addSublayer(ovalLayer)
    }

    func color(_ color: UIColor) {
        self.color = color
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        // Shape-layer paths use local coordinates sized to the current view bounds.
        let drawingBounds = CGRect(origin: .zero, size: bounds.size)
        let guideBounds = fillsAvailableHeight ? drawingBounds.inset(by: safeAreaInsets) : drawingBounds
        let topInset = fillsAvailableHeight ? 12 : max(100, safeAreaInsets.top + 64)
        let maxHeight = fillsAvailableHeight ? guideBounds.height : guideBounds.height * 0.65
        let availableWidth = max(0, guideBounds.width - 2 * 20)
        let availableHeight = max(0, min(maxHeight, guideBounds.height - topInset - 12))

        // Keep the same 3:4 portrait aspect ratio as the SwiftUI capture overlay.
        let ovalHeight = min(availableHeight, availableWidth / Self.widthToHeightRatio)
        let ovalWidth = ovalHeight * Self.widthToHeightRatio
        let ovalY = fillsAvailableHeight ? guideBounds.midY - ovalHeight / 2 : guideBounds.minY + topInset
        let ovalRect = CGRect(x: guideBounds.midX - ovalWidth / 2, y: ovalY, width: ovalWidth, height: ovalHeight)
        let ovalPath = ovalHeight > 0 ? UIBezierPath(ovalIn: ovalRect) : UIBezierPath()
        let outOvalPath = UIBezierPath(rect: drawingBounds)
        outOvalPath.append(ovalPath)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        maskLayer.frame = bounds
        maskLayer.path = outOvalPath.cgPath
        ovalLayer.frame = bounds
        ovalLayer.path = ovalPath.cgPath
        CATransaction.commit()
    }
}


extension DASFaceIFPAuthenticatorViewController : @MainActor DASFaceCaptureDelegate {
    
    func faceCaptureDidUpdate(status: DFSCaptureStatus, message: String, image: UIImage?) {
        // Custom view status messages
        if trueDepthAssessmentEnabled && status == .done {
            statusLabel?.text = "\(message) - Hold still and keep face centered"
        } else {
            statusLabel?.text = message
        }
    }
    
    func faceCaptureDidUpdate(result: Result, image: UIImage) {
        DispatchQueue.main.async {
            if result.hasAcceptableQuality && result.isFaceCentered {
                self.oval?.color(.systemGreen)
            } else {
                self.oval?.color(.systemRed)
            }
        }
    }
    
    func faceCaptureDidFail(error: Error) {
        
        // Capture failed and retry is allowed.
        DispatchQueue.main.async {
            self.busyIndicator.isHidden = true
            self.statusLabel?.isHidden = false
            self.statusLabel?.text = error.localizedDescription
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                self.statusLabel?.isHidden = true
                self.retryButton?.isHidden = false
                if error._code == DASAuthenticatorError.authenticatorAuthTokenMismatch.rawValue {
                    self.capture?.cancel() {
                        self.singleAuthenticatorContext?.completeCapture(error: .cancelled)
                    }
                }
            }
        }
    }
    
    // Custom view and overlay
    func faceCaptureShouldUseView(frame: CGRect) -> UIView? {
        if useCustomView {
            return createCustomView(frame: frame)
        }
        
        return nil
    }
    
    func faceCaptureWillSubmit(image: UIImage) -> Bool {
        vibrate()
        
        // Custom view button logic
        // Only show retry and confirm for registration
        if isRegistration {
            self.retryButton?.isHidden = false
            self.confirmButton?.isHidden = false
        } else {
            self.busyIndicator.isHidden = false
            self.busyIndicator.startAnimating()
        }
        
        self.statusLabel?.isHidden = true
        
        // Don't auto submit the image if using a custom view
        if useCustomView {
            // If it is a registration don't submit the image unless the confirm button is pressed, if
            // authentication just submit the image.
            return !isRegistration
        }
        
        return true
    }
}
