//
//  ImageEnhancer.swift
//  BlurryToClearImage
//
//  Created by Symunur Rahman on 30/9/26.
//

import UIKit
import CoreImage

/*
 Core Image Filters Explained
 CISharpenLuminance: Focuses strictly on sharpening the brightness detail of the image rather than the colors. This prevents color artifacts and rainbow noise from appearing in your photo.
 CIUnsharpMask: Increases the contrast along the edges of objects in the photo. It makes details pop out, giving the human eye the illusion that the image is significantly more in-focus.
 */

class ImageEnhancer {
    
    /// Automatically enhances a blurry image by increasing sharpness and luminance contrast.
    /// - Parameters:
    ///   - inputImage: The original blurry UIImage.
    ///   - sharpness: The intensity of the sharpening effect (Default: 0.8, range typically 0.0 to 2.0).
    ///   - intensity: The intensity of the unsharp mask (Default: 0.5).
    /// - Returns: A sharpened, enhanced UIImage, or nil if processing fails.
    static func autoSharpen(inputImage: UIImage, sharpness: Float = 0.8, intensity: Float = 0.5) -> UIImage? {
        // 1. Convert UIImage to CIImage
        guard let ciInput = CIImage(image: inputImage) else { return nil }
        
        // 2. Initialize the Core Image Context (reusable for performance)
        let context = CIContext(options: nil)
        
        // 3. Apply CISharpenLuminance to target detail crispness
        let sharpenFilter = CIFilter(name: "CISharpenLuminance")
        sharpenFilter?.setValue(ciInput, forKey: kCIInputImageKey)
        sharpenFilter?.setValue(sharpness, forKey: kCIInputSharpnessKey)
        
        guard let sharpenedOutput = sharpenFilter?.outputImage else { return nil }
        
        // 4. Apply CIUnsharpMask to enhance edges and reduce perceived blur
        let unsharpFilter = CIFilter(name: "CIUnsharpMask")
        unsharpFilter?.setValue(sharpenedOutput, forKey: kCIInputImageKey)
        unsharpFilter?.setValue(intensity, forKey: kCIInputIntensityKey)
        unsharpFilter?.setValue(2.5, forKey: kCIInputRadiusKey) // Radius of the edge effect
        
        guard let finalOutput = unsharpFilter?.outputImage else { return nil }
        
        // 5. Render back to CGImage to preserve orientation and scale
        if let cgImage = context.createCGImage(finalOutput, from: finalOutput.extent) {
            return UIImage(cgImage: cgImage, scale: inputImage.scale, orientation: inputImage.imageOrientation)
        }
        
        return nil
    }
    
    static func sharpenImage(image: UIImage, sharpness: Float = 0.8) -> UIImage? {
        // 1. Convert UIImage to CIImage
        guard let ciInput = CIImage(image: image) else { return nil }
        
        // 2. Instantiate the sharpening filter
        guard let filter = CIFilter(name: "CISharpenLuminance") else { return nil }
        filter.setValue(ciInput, forKey: kCIInputImageKey)
        filter.setValue(sharpness, forKey: kCIInputSharpnessKey) // Default is typically 0.4
        
        // 3. Render the output back to UIImage
        guard let ciOutput = filter.outputImage else { return nil }
        let context = CIContext(options: nil)
        
        if let cgImage = context.createCGImage(ciOutput, from: ciOutput.extent) {
            return UIImage(cgImage: cgImage)
        }
        
        return nil
    }
}
