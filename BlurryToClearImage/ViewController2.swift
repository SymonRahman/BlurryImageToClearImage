//
//  ViewController2.swift
//  BlurryToClearImage
//
//  Created by Symunur Rahman on 25/11/26.
//

import UIKit
import PhotosUI

class ViewController2: UIViewController {
    
    @IBOutlet weak var sharpnessSlider: UISlider!
    @IBOutlet weak var blurImageView: UIImageView!
    @IBOutlet weak var enhanceImageView: UIImageView!
    
    private var sharpenEngine: LiveImageSharpenEngine?
    private var isProcessing = false
    private var pendingRequest = false

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    
}

//MARK: For Camera
extension ViewController2:UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        
        // Use .editedImage if allowsEditing is true, otherwise use .originalImage
        if let editedImage = info[.editedImage] as? UIImage {
            blurImageView.image = editedImage
            setupLiveEngine(blurryImage: editedImage)
        } else if let originalImage = info[.originalImage] as? UIImage {
            blurImageView.image = originalImage
           setupLiveEngine(blurryImage: originalImage)
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

//MARK: Photo Picker Delegate
extension ViewController2: PHPickerViewControllerDelegate {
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
                        self.setupLiveEngine(blurryImage: selectedImage)
                    }
                }
            }
        }
    }
}

//MARK: Extra Functionalities
extension ViewController2 {
    private func applyLiveSharpen(value: Float) {
        isProcessing = true
        
        // Scale intensity loosely alongside sharpness for best aesthetic results
        let dynamicIntensity = value * 0.5
        
        DispatchQueue.global(qos: .userInteractive).async { [weak self] in
            guard let self = self, let engine = self.sharpenEngine else { return }
            
            let updatedImage = engine.process(sharpness: value, intensity: dynamicIntensity)
            
            DispatchQueue.main.async {
                if let finalImg = updatedImage {
                    self.enhanceImageView.image = finalImg
                }
                
                self.isProcessing = false
                
                // If the user moved the slider while we were rendering, catch up immediately
                if self.pendingRequest {
                    self.pendingRequest = false
                    self.applyLiveSharpen(value: self.sharpnessSlider.value)
                }
            }
        }
    }
    
    func setupPhotoPicker() {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }
    
    func setupLiveEngine(blurryImage: UIImage) {
        // Load the blurry base image into our performance engine
        sharpenEngine = LiveImageSharpenEngine(image: blurryImage)
    }
    
    @IBAction func sliderValueChanged(_ sender: UISlider) {
        let sliderValue = sender.value
        
        // Throttle execution so the background threads don't queue up and cause lag
        guard !isProcessing else {
            pendingRequest = true
            return
        }
        
        applyLiveSharpen(value: sliderValue)
    }
    
    //MARK: Button Actions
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
