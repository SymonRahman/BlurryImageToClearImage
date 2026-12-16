//
//  ProcessImage.swift
//  BlurryToClearImage
//
//  Created by Symunur Rahman on 8/10/26.
//

//https://huggingface.co/VincentGOURBIN/RealESRGAN-CoreML/tree/main
//https://github.com/john-rocky/CoreML-Models#sinsr
import UIKit
import CoreML
import Vision
import CoreImage

class ProcessImage {
    
    // CoreImage context should be reused for better memory performance
    static let ciContext = CIContext()
    
    static func process(image: UIImage, completion: @escaping (UIImage?) -> Void) {
        // Vision requires a CGImage to work with
        guard let cgImage = image.cgImage else {
            showErrorOnMain("Failed to read image data.")
            completion(nil)
            return
        }
        
        do {
            // 1. Configure the model to use the Neural Engine / GPU for best performance
            let config = MLModelConfiguration()
            config.computeUnits = .all
            
            // 2. Initialize the auto-generated Core ML model class.
            // NOTE: Replace "RealESRGAN" if your model has a different class name in Xcode!
            let coreMLModel = try photo2cartoon(configuration: config)
            
            // 3. Wrap it in a Vision Model
            let visionModel = try VNCoreMLModel(for: coreMLModel.model)
            
            // 4. Create the Vision Request
            let request = VNCoreMLRequest(model: visionModel) { request, error in
                if let error = error {
                    self.showErrorOnMain("Vision request failed: \(error.localizedDescription)")
                    DispatchQueue.main.async {
                        completion(nil)
                    }
                    return
                }
                
                // 5. Extract the output CVPixelBuffer (Image-to-Image models output this format)
                guard let results = request.results as? [VNPixelBufferObservation],
                      let pixelBuffer = results.first?.pixelBuffer else {
                    self.showErrorOnMain("Model did not return a valid image.")
                    DispatchQueue.main.async {
                        completion(nil)
                    }
                    return
                }
                
                // 6. Convert the output CVPixelBuffer back to a UIImage
                let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
                guard let outputCGImage = self.ciContext.createCGImage(ciImage, from: ciImage.extent) else {
                    self.showErrorOnMain("Failed to render output image.")
                    DispatchQueue.main.async {
                        completion(nil)
                    }
                    return
                }
                
                let upscaledImage = UIImage(cgImage: outputCGImage)
                
                // 7. Update UI safely on the Main Thread
                DispatchQueue.main.async {
                    completion(upscaledImage)
                }
            }
            
            // Core ML models often require specific, fixed input sizes (e.g., 512x512).
            // .scaleFit ensures Vision resizes your input correctly before feeding it to the model.
            request.imageCropAndScaleOption = VNImageCropAndScaleOption.scaleFit
            
            // 8. Execute the request
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try handler.perform([request])
            
        } catch {
            showErrorOnMain("Model initialization failed: \(error.localizedDescription)")
        }
    }
    
    // Helper to handle errors gracefully
    static func showErrorOnMain(_ message: String) {
        print("Error: \(message)")
    }
}
