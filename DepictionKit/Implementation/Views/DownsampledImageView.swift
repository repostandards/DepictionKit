import UIKit

internal class DownsampledImageView: UIImageView {
    
    var onLoad: ((UIImage) -> Void)?
    
    private let url: URL
    private let context: DepictionContext
    private let maximumDisplaySize: () -> CGSize
    private var requestedPixelSize = CGSize.zero
    
    init(url: URL, context: DepictionContext, maximumDisplaySize: @escaping () -> CGSize) {
        self.url = url
        self.context = context
        self.maximumDisplaySize = maximumDisplaySize
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        ignoreIntrinsicContentSize()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        if window != nil {
            loadUnlessSharpEnough()
        }
    }
    
    private func loadUnlessSharpEnough() {
        let size = maximumDisplaySize()
        let scale = max(traitCollection.displayScale, 1)
        let pixelSize = CGSize(width: size.width * scale, height: size.height * scale)
        let isLargerThanRequested = pixelSize.width > requestedPixelSize.width || pixelSize.height > requestedPixelSize.height
        guard pixelSize.width > 0, pixelSize.height > 0, isLargerThanRequested else { return }
        requestedPixelSize = pixelSize
        
        let fillsSize = contentMode == .scaleAspectFill
        Task { [weak self, url, context] in
            guard let data = await context.host?.imageData(for: url),
                  let image = await ImageDownsampler.thumbnail(from: data, displayedAt: pixelSize, fillsSize: fillsSize),
                  let self, self.requestedPixelSize == pixelSize else { return }
            self.image = image
            self.onLoad?(image)
        }
    }
    
}
