Pod::Spec.new do |s|
  s.name             = 'GhanaCardSDK'
  s.version          = '1.0.0'
  s.summary          = 'Ghana Card scanner and data extractor SDK for iOS.'
  s.description      = <<-DESC
    GhanaCardSDK provides a drop-in SwiftUI scanner that reads both sides
    of a Ghana National ID card and extracts all fields including MRZ data
    and the passport photo.
  DESC

  s.homepage         = 'https://www.codelyticalhub.com'
  s.license          = { :type => 'Commercial', :text => 'Copyright CodeLytical. All rights reserved.' }
  s.author           = { 'CodeLytical' => 'codelyticalhub@gmail.com' }
  s.platform         = :ios, '15.0'
  s.swift_version    = '5.9'

  s.source = {
    :http => 'https://github.com/CodeLytialHub/ghana-card-ios/releases/download/1.0.0/GhanaCardSDK.xcframework.zip'
  }

  s.vendored_frameworks = 'GhanaCardSDK.xcframework'
  s.frameworks = 'AVFoundation', 'UIKit', 'CoreImage', 'CoreMedia', 'CoreVideo'
end