//
//  ViewController3.swift
//  BlurryToClearImage
//
//  Created by Symunur Rahman on 25/11/26.
//

import UIKit
import PhotosUI

class ViewController3: UIViewController {
    
    @IBOutlet weak var blurImageView: UIImageView!
    @IBOutlet weak var enhanceImageView: UIImageView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
}


//MARK: For Camera
extension ViewController3:UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        
        // Use .editedImage if allowsEditing is true, otherwise use .originalImage
        if let editedImage = info[.editedImage] as? UIImage {
            blurImageView.image = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            blurImageView.image = originalImage
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

//MARK: Photo Picker Delegate
extension ViewController3: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        // Dismiss the picker layer immediately
        picker.dismiss(animated: true)
        
        // Get the first item provider from the results
        guard let provider = results.first?.itemProvider else { return }
        
        // Check if the item provider can load a UIImage object
        if provider.canLoadObject(ofClass: UIImage.self) {
            provider.loadObject(ofClass: UIImage.self) { image, error in
                // UI updates must happen on the Main Thread
                DispatchQueue.main.async {
                    if let selectedImage = image as? UIImage {
                        self.blurImageView.image = selectedImage
                    }
                }
            }
        }
    }
}

//MARK: Extra Functionalities
extension ViewController3 {
    func setupPhotoPicker() {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }
    
    //MARK: Button Actions
    @IBAction func enhanceImageButtonAction(_ sender: UIButton) {
        guard let image = blurImageView.image else { return }
        activityIndicator.startAnimating()
        sender.isEnabled = false
        
        DispatchQueue.global(qos: .userInitiated).async {
            ProcessImage.process(image: image) { finalImage in
                self.activityIndicator.stopAnimating()
                sender.isEnabled = true
                self.enhanceImageView.image = finalImage?.fixedOrientation()
            }
        }
    }
    
    @IBAction func cameraButtonAction(_ sender: UIButton) {
        // Verify the device has a camera (simulators do not)
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            print("Camera is not available on this device.")
            return
        }
        
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.allowsEditing = true // Set to false if you want the uncropped original
        picker.cameraDevice = .front
        picker.delegate = self
        present(picker, animated: true)
    }
    
    
    @IBAction func photosButtonAction(_ sender: UIButton) {
        setupPhotoPicker()
    }
}
