import UIKit
import Flutter
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, UIDocumentPickerDelegate {

    var flutterResult: FlutterResult?

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    // Use this helper to attach channel after Flutter is ready
    override func applicationDidBecomeActive(_ application: UIApplication) {
        guard let controller = window?.rootViewController as? FlutterViewController else { return }
        let channel = FlutterMethodChannel(name: "custom_file_picker", binaryMessenger: controller.binaryMessenger)
        
        // Only set handler once
        channel.setMethodCallHandler { [weak self] call, result in
            if call.method == "pickFile" {
                self?.flutterResult = result
                self?.presentPicker(from: controller)
            }
        }
    }
    
    func presentPicker(from controller: UIViewController) {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.movie])
        picker.delegate = self
        picker.allowsMultipleSelection = false
        controller.present(picker, animated: true)
    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        flutterResult?(urls.first?.path)
        flutterResult = nil
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        flutterResult?(nil)
        flutterResult = nil
    }
}