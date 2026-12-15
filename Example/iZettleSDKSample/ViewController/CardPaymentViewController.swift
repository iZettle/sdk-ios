//
//  CardPaymentViewController.swift
//  iZettle SDK Sample
//
//  Created by Mohanna Zakizadeh on 2024-10-14.
//  Copyright © 2024 iZettle. All rights reserved.
//

import UIKit
import iZettleSDK

private extension ProcessingStrategy {
    static let selectableCases: [ProcessingStrategy] = [.onlineOnly, .offlineOnly, .onlinePreferred]
    
    var title: String {
        switch self {
        case .onlineOnly: return "Online"
        case .offlineOnly: return "Offline"
        case .onlinePreferred: return "Online Preferred"
        @unknown default: return "Unknown"
        }
    }
}

class CardPaymentViewController: UIViewController {
    
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var stepper: UIStepper!
    @IBOutlet weak var tippingSettingsButton: UIButton!
    @IBOutlet weak var tippingSwitch: UISwitch!
    @IBOutlet weak var lastPaymentInfoToolBar: UIToolbar!
    @IBOutlet weak var chargeButton: UIButton!
    
    private let processingStrategyControl = UISegmentedControl(
        items: ProcessingStrategy.selectableCases.map(\.title)
    )
    private var selectedProcessingStrategy: ProcessingStrategy = .onlineOnly
    
    private var lastPaymentInfo: iZettleSDKPaymentInfoProtocol?
    private var lastReference: String?
    private var timestamp: Date?
    private var lastError: Error?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tippingSettingsButton.setTitle("", for: .normal)
        amountLabel.text = "10.0"
        stepper.value = Double(amountLabel.text ?? "0") ?? 0.0
        setupProcessingStrategyControl()
    }
    
    
    // MARK: - User Interaction
    
    @IBAction func tippingStyleValueChanged(_ sender: UISwitch) {
        
        if tippingSwitch.isOn {
            tippingSettingsButton.isEnabled = true
        } else {
            tippingSettingsButton.isEnabled = false
        }
    }
    
    
    @IBAction func tippingSettingsButtonTapped(_ sender: UIButton) {
        let tippingSettingsVC = UINavigationController(rootViewController: TippingSettingsViewController())
        present(tippingSettingsVC, animated: true)
    }
    
    @objc private func processingStrategyChanged(_ sender: UISegmentedControl) {
        selectedProcessingStrategy = ProcessingStrategy.selectableCases[sender.selectedSegmentIndex]
    }
    
    @IBAction func stepperValueChanged(_ sender: UIStepper) {
        amountLabel.text = String(format: "%.1f", sender.value)
    }
    
    @IBAction func charge(_ sender: Any) {
        lastReference = makeUniqueRefrence()
        let amount = NSDecimalNumber(string: amountLabel.text)
        
        let completion: iZettleSDK.iZettleSDKChargeCompletion = { [weak self] paymentInfo, error in
            self?.lastPaymentInfo = paymentInfo
            self?.lastError = error
            self?.timestamp = Date()
            
            self?.updateLastPaymentToolbar()
            self?.showConsole()
        }
        
        if #available(iOS 18.0, *) {
            iZettleSDK.shared().charge(
                amount: amount,
                processingStrategy: selectedProcessingStrategy,
                tippingConfiguration: getSelectedTippingConfiguration(),
                reference: lastReference,
                payPalPartnerPayeePricingTierId: nil,
                presentFrom: self,
                completion: completion
            )
        } else {
            iZettleSDK.shared().charge(
                amount: amount,
                tippingConfiguration: getSelectedTippingConfiguration(),
                reference: lastReference,
                presentFrom: self,
                completion: completion
            )
        }
    }
    
    @IBAction func lastPaymentInfo(_ sender: Any) {
        if let lastReference {
            iZettleSDK.shared().retrievePaymentInfo(for: lastReference, presentFrom: self) { [weak self] paymentInfo, error in
                self?.lastPaymentInfo = paymentInfo
                self?.lastError = error
                self?.showConsole()
            }
        }
    }
    
    @IBAction func refundLastPayment(_ sender: Any) {
        let paymentReference = lastReference
        lastReference = makeUniqueRefrence()
        
        if let paymentReference {
            iZettleSDK.shared().refund(amount: nil, ofPayment: paymentReference, withRefundReference: lastReference, presentFrom: self) { [weak self] paymentInfo, error in
                self?.lastPaymentInfo = paymentInfo
                self?.lastError = error
                self?.showConsole()
            }
        }
        
    }
    
    // MARK: - Segue
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showConsole" && sender as? UIViewController ==  self {
            if let console = segue.destination as? ConsoleViewController {
                if let lastError = lastError {
                    console.add(toLog: lastError)
                } else {
                    console.add(toLog: lastPaymentInfo)
                }
            }
        }
    }
    
    // MARK: - Helpers
    private func makeUniqueRefrence() -> String {
        return UUID().uuidString
    }
    
    func getSelectedTippingConfiguration() -> IZSDKTippingConfiguration {

        guard tippingSwitch.isOn else {
            return .disabled()
        }

        let zettleReaderTippingStyle = IZZettleReaderTippingStyle(rawValue: TippingSettingsStorage.shared.zettleReaderTippingStyle) ?? .none
        let paypalReaderTippingStyle = IZPayPalReaderTippingStyle(rawValue: TippingSettingsStorage.shared.paypalReaderTippingStyle) ?? .none

        if let storedPaypalReaderPredefinedTips = TippingSettingsStorage.shared.paypalReaderPredefinedTips {
            return IZSDKTippingConfiguration(
                zettleReaderTippingStyle: zettleReaderTippingStyle,
                paypalReaderTippingStyle: paypalReaderTippingStyle,
                paypalReaderPredefinedTippingValues: IZSDKPredefinedTippingValues(
                    option1: storedPaypalReaderPredefinedTips[0],
                    option2: storedPaypalReaderPredefinedTips[1],
                    option3: storedPaypalReaderPredefinedTips[2]
                )
            )
        } else {
            return IZSDKTippingConfiguration(
                zettleReaderTippingStyle: zettleReaderTippingStyle,
                paypalReaderTippingStyle: paypalReaderTippingStyle
            )
        }
    }
    
    private func setupProcessingStrategyControl() {
        processingStrategyControl.translatesAutoresizingMaskIntoConstraints = false
        processingStrategyControl.apportionsSegmentWidthsByContent = true
        processingStrategyControl.selectedSegmentIndex = ProcessingStrategy.selectableCases.firstIndex(of: selectedProcessingStrategy) ?? 0
        processingStrategyControl.addTarget(self, action: #selector(processingStrategyChanged(_:)), for: .valueChanged)
        // The charge API that accepts a processing strategy requires iOS 18.
        if #unavailable(iOS 18.0) {
            processingStrategyControl.isEnabled = false
        }
        view.addSubview(processingStrategyControl)
        
        NSLayoutConstraint.activate([
            processingStrategyControl.topAnchor.constraint(equalTo: chargeButton.bottomAnchor, constant: 20),
            processingStrategyControl.leadingAnchor.constraint(equalTo: chargeButton.leadingAnchor),
            processingStrategyControl.trailingAnchor.constraint(equalTo: chargeButton.trailingAnchor)
        ])
    }
    
    private func showConsole() {
        performSegue(withIdentifier: "showConsole", sender: self)
    }
    
    private func updateLastPaymentToolbar() {
        lastPaymentInfoToolBar.isHidden = !((lastPaymentInfo != nil))
        
        if !(lastPaymentInfoToolBar.isHidden), let timestamp {
            let lastPaymentBarButton = lastPaymentInfoToolBar.items?.first
            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .none
            dateFormatter.timeStyle = .medium
            lastPaymentBarButton?.title = "Last payment, \(dateFormatter.string(from: timestamp))"
        }
    }
    
}
