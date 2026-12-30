import UIKit

private extension UIColor {
    static let sileoRatingGray = UIColor(white: 161 / 255, alpha: 1)
}

private extension UIEdgeInsets {
    static func headingInsets(useMargins: Bool, useBottomMargin: Bool, top: CGFloat, bottom: CGFloat) -> UIEdgeInsets {
        guard useMargins else { return .zero }
        return UIEdgeInsets(top: top, left: DepictionView.horizontalMargin, bottom: useBottomMargin ? bottom : 0, right: DepictionView.horizontalMargin)
    }
}

extension LegacyHeaderProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        LabelView(text: title,
                  style: .init(font: .systemFont(ofSize: 22, weight: useBoldText ? .bold : .regular),
                               color: useBoldText ? context.textColor : context.theme.secondaryTextColor,
                               alignment: alignment.alignment,
                               insets: .headingInsets(useMargins: useMargins, useBottomMargin: useBottomMargin, top: 8, bottom: 8),
                               minimumTextHeight: 26,
                               isHeading: true),
                  context: context)
    }
    
}

extension LegacySubheaderProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        LabelView(text: title,
                  style: .init(font: .systemFont(ofSize: 14, weight: useBoldText ? .semibold : .regular),
                               color: useBoldText ? context.textColor : context.theme.secondaryTextColor,
                               alignment: alignment.alignment,
                               insets: .headingInsets(useMargins: useMargins, useBottomMargin: useBottomMargin, top: 20, bottom: 20),
                               minimumTextHeight: 20,
                               isHeading: useBoldText),
                  context: context)
    }
    
}

extension LegacyLabelProperties: RenderableProperties {
    
    private var insets: UIEdgeInsets {
        guard useMargins else { return .zero }
        let margin = DepictionView.horizontalMargin
        var insets = margins?.insets ?? UIEdgeInsets(top: margin, left: margin, bottom: margin, right: margin)
        if insets.left == 0 {
            insets.left = margin
        }
        if insets.right == 0 {
            insets.right = margin
        }
        if !usePadding {
            insets.top = 0
            insets.bottom = 0
        }
        return insets
    }
    
    func makeView(context: DepictionContext) -> DepictionView {
        let weight = fontWeight.flatMap { FontWeight(rawValue: $0.lowercased()) } ?? .regular
        return LabelView(text: text,
                         style: .init(font: .systemFont(ofSize: CGFloat(fontSize), weight: weight.fontWeight),
                                      color: textColor?.color.dynamicColor ?? context.textColor,
                                      alignment: alignment.alignment,
                                      insets: insets,
                                      minimumTextHeight: 20),
                         context: context)
    }
    
}

extension LegacyMarkdownProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        let defaults = TextView.defaultInsets
        return TextView(content: .init(text: markdown, format: useRawFormat ? .html : .markdown),
                        insets: UIEdgeInsets(top: useSpacing ? defaults.top : 0,
                                             left: useMargins ? defaults.left : 0,
                                             bottom: useSpacing ? defaults.bottom : 0,
                                             right: useMargins ? defaults.right : 0),
                        context: context)
    }
    
}

extension LegacyImageProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        let xPaddingPerSide = xPadding / 2
        return ImageView(url: url,
                  altText: accessibilityText ?? "",
                  style: .init(size: MediaSize(width: width, height: height),
                               cornerRadius: cornerRadius,
                               alignment: alignment.alignment,
                               inset: CGFloat(max(xPaddingPerSide, horizontalPadding, 0)),
                               contentMode: .scaleAspectFill),
                  context: context)
    }
    
}

extension LegacyScreenshotsProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        guard let content = (isPad ? ipad : iphone) ?? contentForAnyDevice ?? iphone ?? ipad else {
            return SpacerView(spacing: 0, context: context)
        }
        return ScreenshotsView(items: content.screenshots.map {
                                   ScreenshotItem(url: $0.url, altText: $0.accessibilityText, isVideo: $0.video, fullSizeURL: $0.fullSizeURL)
                               },
                               itemSize: content.itemSize.size,
                               cornerRadius: content.itemCornerRadius,
                               context: context)
    }
    
}

extension LegacyVideoProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        let mode: VideoViewProperties.VideoAutoplay = !autoplay ? .disabled : (loop ? .loop : .once)
        return VideoView(player: VideoPlayerView(url: url, autoplay: mode, showsControls: showPlaybackControls),
                         altText: nil,
                         style: .init(size: MediaSize(width: width, height: height),
                                      cornerRadius: cornerRadius,
                                      alignment: alignment.alignment,
                                      inset: 0),
                         context: context)
    }
    
}

extension LegacyWebProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        VideoView(player: WebPlayerView(url: url, context: context),
                  altText: nil,
                  style: .init(size: MediaSize(width: width, height: height),
                               cornerRadius: cornerRadius,
                               alignment: alignment.alignment,
                               inset: 0),
                  context: context)
    }
    
}

extension LegacyStackProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        StackView(children: views,
                  axis: orientation == .landscape ? .horizontal : .vertical,
                  rowLayout: .equalWidths,
                  horizontalPadding: CGFloat(xPadding),
                  backgroundColor: backgroundColor?.color.dynamicColor ?? .clear,
                  context: context)
    }
    
}

extension LegacyAutoStackProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        FlowView(children: views.map { ($0.view, $0.preferredWidth) },
                 spacing: horizontalSpacing,
                 backgroundColor: backgroundColor?.color.dynamicColor ?? .clear,
                 context: context)
    }
    
}

extension LegacyLayerProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        LayerView(children: views, context: context)
    }
    
}

extension LegacyTabProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        TabView(items: tabs.map { .init(title: $0.tabname, children: [$0.view]) }, context: context)
    }
    
}

extension LegacyMinVersionProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        view.makeView(context: context)
    }
    
}

extension LegacyButtonProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        var contentContext = context.inRow(false)
        contentContext.legacyButtonTextColor = isLink ? context.tintColor : .white
        
        let content = view?.makeView(context: contentContext)
            ?? LabelView(text: text ?? "",
                         style: .init(font: .systemFont(ofSize: 16, weight: .semibold),
                                      color: contentContext.textColor,
                                      alignment: .center,
                                      minimumTextHeight: isLink ? 30 : 40),
                         context: contentContext)
        let padding = CGFloat(max(yPadding, 0))
        return ButtonView(content: content,
                          style: .init(backgroundColor: isLink ? .clear : context.tintColor,
                                       cornerRadius: isLink ? 0 : 10,
                                       outerInsets: isLink ? .zero : UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8),
                                       contentInsets: UIEdgeInsets(top: padding, left: 0, bottom: padding, right: 0)),
                          action: action,
                          backupAction: backupAction,
                          external: openExternal,
                          context: context)
    }
    
}

extension LegacyTableTextProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        TableItemView(title: title, text: text, titleColor: context.theme.secondaryTextColor, context: context)
    }
    
}

extension LegacyTableButtonProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        ButtonView(content: TableButtonContentView(title: title, icon: nil, context: context),
                   style: .init(),
                   action: action,
                   backupAction: backupAction,
                   external: openExternal,
                   context: context)
    }
    
}

extension LegacySeparatorProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        SeparatorView(direction: .horizontal, verticalSpacing: 1, context: context)
    }
    
}

extension LegacySpacerProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        SpacerView(spacing: spacing, context: context.inRow(false))
    }
    
}

extension LegacyRatingProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        RatingView(rating: rating,
                   style: .init(color: .sileoRatingGray,
                                starSize: 19,
                                spacing: 1,
                                alignment: alignment.alignment,
                                insets: UIEdgeInsets(top: 20, left: 0, bottom: 1, right: 0)),
                   context: context)
    }
    
}

extension LegacyReviewProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        ReviewView(title: title,
                   author: author,
                   rating: rating,
                   ratingColor: .sileoRatingGray,
                   content: .init(text: markdown, format: .markdown),
                   context: context)
    }
    
}
