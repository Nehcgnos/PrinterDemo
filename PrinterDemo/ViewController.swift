//
//  ViewController.swift
//  PrinterDemo
//
//  Created by Nehcgnos on 2025/12/19.
//

import StarIO10
import UIKit

class ViewController: UIViewController {
    private var manager: (any StarDeviceDiscoveryManager)?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .lightGray
        StarXpandCommand.initialize()
        StarIO10Logger.shared.start()
    }

    @IBAction
    func discover(_ sender: Any) {
        print("start discover")
        do {
            manager?.stopDiscovery()
            var interfaceTypeArray: [InterfaceType] = []
            interfaceTypeArray.append(InterfaceType.bluetoothLE)
            interfaceTypeArray.append(InterfaceType.bluetooth)
            try manager = StarDeviceDiscoveryManagerFactory.create(interfaceTypes: interfaceTypeArray)

            manager?.discoveryTime = 5000

            manager?.delegate = self

            try manager?.startDiscovery()

        } catch {
            print("Error: \(error)")
        }
    }

    @IBAction
    func demoPrint(_ sender: Any) {
        let printer = StarPrinter(.init(
            interfaceType: .bluetooth,
            identifier: "Star Micronics",
            autoSwitchInterface: true
        ))
        let builder = StarXpandCommand.StarXpandCommandBuilder()
        _ = builder.addDocument(StarXpandCommand.DocumentBuilder()
            // To open a cash drawer, comment out the following code.
//          .addDrawer(StarXpandCommand.DrawerBuilder()
//              .actionOpen(StarXpandCommand.Drawer.OpenParameter())
//          )
            .addPrinter(StarXpandCommand.PrinterBuilder()
                .styleInternationalCharacter(.usa)
                .styleCharacterSpace(0)
                .styleAlignment(.center)
                .actionPrintText("Star Clothing Boutique\n" +
                                 "123 Star Road\n" +
                                 "City, State 12345\n" +
                                 "\n")
                .styleAlignment(.left)
                .actionPrintText("Date:MM/DD/YYYY    Time:HH:MM PM\n" +
                                 "--------------------------------\n" +
                                 "\n")
                .add(
                    StarXpandCommand.PrinterBuilder()
                        .styleBold(true)
                        .actionPrintText("SALE \n")
                    )
                .actionPrintText("SKU         Description    Total\n" +
                                 "300678566   PLAIN T-SHIRT  10.99\n" +
                                 "300692003   BLACK DENIM    29.99\n" +
                                 "300651148   BLUE DENIM     29.99\n" +
                                 "300642980   STRIPED DRESS  49.99\n" +
                                 "300638471   BLACK BOOTS    35.99\n" +
                                 "\n" +
                                 "Subtotal                  156.95\n" +
                                 "Tax                         0.00\n" +
                                 "--------------------------------\n")
                .actionPrintText("Total     ")
                .add(
                    StarXpandCommand.PrinterBuilder()
                        .styleMagnification(StarXpandCommand.MagnificationParameter(width: 2, height: 2))
                        .actionPrintText("   $156.95\n")
                    )
                .actionPrintText("--------------------------------\n" +
                                 "\n" +
                                 "Charge\n" +
                                 "156.95\n" +
                                 "Visa XXXX-XXXX-XXXX-0123\n" +
                                 "\n")
                .add(
                    StarXpandCommand.PrinterBuilder()
                        .styleInvert(true)
                        .actionPrintText("Refunds and Exchanges\n")
                    )
                .actionPrintText("Within ")
                .add(
                    StarXpandCommand.PrinterBuilder()
                        .styleUnderLine(true)
                        .actionPrintText("30 days")
                    )
                .actionPrintText(" with receipt\n" +
                                 "And tags attached\n" +
                                 "\n")
                .styleAlignment(.center)
                .actionPrintBarcode(
                    StarXpandCommand.Printer.BarcodeParameter(content: "0123456", symbology: .jan8)
                        .setBarDots(3)
                        .setHeight(5)
                        .setPrintHRI(true)
                )
                .actionFeedLine(1)
                .actionPrintQRCode(
                    StarXpandCommand.Printer.QRCodeParameter(content: "Hello World.\n")
                        .setLevel(.l)
                        .setCellSize(8)
                )
                .actionCut(StarXpandCommand.Printer.CutType.partial)
            )
        )
        
        let command = builder.getCommands()
        
        Task {
            do {
                try await printer.open()
                defer {
                    Task {
                        await printer.close()
                    }
                }
                
                try await printer.print(command: command)
                
                print("Success")
            } catch let error {
                print("Error: \(error)")
            }
        }
    }
}

extension ViewController: StarDeviceDiscoveryManagerDelegate {
    func manager(_ manager: any StarDeviceDiscoveryManager, didFind printer: StarPrinter) {
        print(#function, printer)
    }

    func managerDidFinishDiscovery(_ manager: any StarDeviceDiscoveryManager) {
        print(#function)
    }
}
