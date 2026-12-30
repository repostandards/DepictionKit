import UIKit

protocol RenderableProperties: ViewProperties {
    @MainActor func makeView(context: DepictionContext) -> DepictionView
}

extension View {
    
    @MainActor func makeView(context: DepictionContext) -> DepictionView {
        if let properties = properties as? any RenderableProperties {
            return properties.makeView(context: context)
        }
        assertionFailure("\(name) can't be rendered")
        return SpacerView(spacing: 0, context: context)
    }
    
}

extension HeadingViewProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        let fontSize: CGFloat
        switch level {
        case ...1: fontSize = 35
        case 2: fontSize = 20
        default: fontSize = 15
        }
        return LabelView(text: text,
                         style: .init(font: .systemFont(ofSize: fontSize, weight: font_weight.fontWeight),
                                      color: text_color?.dynamicColor ?? context.textColor,
                                      alignment: alignment,
                                      wraps: auto_wrap,
                                      isHeading: true),
                         context: context)
    }
    
}

extension TextViewProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        TextView(content: .init(text: content, format: format), context: context.tinted(tint_override))
    }
    
}

extension ImageViewProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        ImageView(url: url,
                  altText: alt_text,
                  style: .init(size: image_size, cornerRadius: corner_radius, alignment: alignment),
                  context: context)
    }
    
}

extension VideoViewProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        let playerView: UIView
        switch player {
        case .native: playerView = VideoPlayerView(url: url, autoplay: autoplay, showsControls: show_controls)
        case .web: playerView = WebPlayerView(url: url, context: context)
        }
        return VideoView(player: playerView,
                         altText: alt_text,
                         style: .init(size: player_size, cornerRadius: corner_radius, alignment: alignment),
                         context: context)
    }
    
}

extension WebPlayerView {
    
    convenience init(url: URL, context: DepictionContext) {
        self.init(url: url) { link in
            context.host?.perform(action: link.absoluteString, backupAction: nil, external: false)
        }
    }
    
}

extension ScreenshotsViewProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        ScreenshotsView(items: screenshots.map { ScreenshotItem(url: $0.url, altText: $0.alt_text) },
                        cornerRadius: corner_radius,
                        context: context)
    }
    
}

extension TableViewProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        TableView(elements: elements, context: context.tinted(tint_override))
    }
    
}

extension ButtonProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        let context = context.tinted(tint_override)
        return ButtonView(content: StackView(children: children, axis: .vertical, context: context.inRow(false)),
                          style: .init(),
                          action: action,
                          external: external,
                          context: context)
    }
    
}

extension SeparatorProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        SeparatorView(direction: direction, context: context)
    }
    
}

extension SpacerProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        SpacerView(spacing: spacing, context: context)
    }
    
}

extension TabViewProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        TabView(items: tabs.map { .init(title: $0.title, children: $0.children) }, context: context)
    }
    
}

extension StackViewProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        if orientation == .horizontal, let scrolling_item_width, scrolling_item_width > 0 {
            return ScrollingRowView(children: children, itemWidth: CGFloat(scrolling_item_width), context: context)
        }
        return StackView(children: children,
                         axis: orientation == .horizontal ? .horizontal : .vertical,
                         showsColumnsOnPad: columns_on_pad,
                         context: context)
    }
    
}

extension RatingProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        RatingView(rating: rating, style: .init(color: context.tintColor, alignment: alignment), context: context)
    }
    
}

extension ReviewProperties: RenderableProperties {
    
    func makeView(context: DepictionContext) -> DepictionView {
        let context = context.tinted(tint_override)
        return ReviewView(title: title,
                          author: author,
                          rating: rating,
                          ratingColor: context.tintColor,
                          content: .init(text: body, format: format),
                          context: context)
    }
    
}
