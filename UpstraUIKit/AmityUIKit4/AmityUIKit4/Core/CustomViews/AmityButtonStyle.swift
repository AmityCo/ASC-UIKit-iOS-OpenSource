//
//  AmityButtonStyle.swift
//  AmityUIKit4
//
//  Created by Nishan Niraula on 28/4/25.
//

import SwiftUI

enum ButtonSize {
    // Takes required width only with padding
    case compact
    
    // Takes full width of the screen
    case expanded
}

/// Supports PrimaryStyle Button as per Figma.
struct AmityPrimaryButtonStyle: ButtonStyle {
    
    @Environment(\.isEnabled) var isEnabled
    
    private let viewConfig: AmityViewConfigController
    private let vPadding: CGFloat
    private let hPadding: CGFloat
    private let size: ButtonSize
    private let radius: CGFloat
    private let backgroundColor: UIColor?
    
    init(viewConfig: AmityViewConfigController, size: ButtonSize = .expanded, hPadding: CGFloat = 16, vPadding: CGFloat = 12, radius: CGFloat = 8, backgroundColor: UIColor? = nil) {
        self.viewConfig = viewConfig
        self.size = size
        self.hPadding = hPadding
        self.vPadding = vPadding
        self.radius = radius
        self.backgroundColor = backgroundColor
    }
    
    func makeBody(configuration: Configuration) -> some View {
        
        let buttonColor = backgroundColor ?? viewConfig.theme.primaryColor
        let isDark = viewConfig.currentStyle == .dark

        buttonContent(configuration: configuration)
            .opacity(isEnabled ? 1 : (isDark ? 0.3 : 1))
            .background(Color(buttonColor).opacity(isEnabled ? 1 : 0.3))
            .cornerRadius(radius)
    }

    @ViewBuilder
    func buttonContent(configuration: Configuration) -> some View {
        switch size {
        case .compact:
            configuration.label
                .modifier(AmityTextViewModifier(textStyle: .bodyBold( configuration.isPressed ? Color(AmityFixedColor.shared.white).opacity(0.5) : Color(AmityFixedColor.shared.white))))
                .padding(.vertical, vPadding)
                .padding(.horizontal, hPadding)
        case .expanded:
            HStack {
                Spacer()
                
                configuration.label
                    .modifier(AmityTextViewModifier(textStyle: .bodyBold( configuration.isPressed ? Color(AmityFixedColor.shared.white).opacity(0.5) : Color(AmityFixedColor.shared.white))))
                    .padding(.vertical, vPadding)
                    .padding(.horizontal, hPadding)
                
                Spacer()
            }
            .contentShape(Rectangle())
        }
    }
}

// Supports Line Style buttons
struct AmityLineButtonStyle: ButtonStyle {
    
    @Environment(\.isEnabled) var isEnabled
    
    private let viewConfig: AmityViewConfigController
    private let vPadding: CGFloat
    private let hPadding: CGFloat
    private let size: ButtonSize
    private let radius: CGFloat
    private let borderColor: UIColor?
    private let contentColor: UIColor?
    private let disabledContentColor: UIColor?
    private let disabledBorderColor: UIColor?
    
    /// Colours left `nil` keep the default look: `baseColor` content, `baseColorShade3` border,
    /// and 60% opacity when disabled.
    init(
        viewConfig: AmityViewConfigController,
        size: ButtonSize = .expanded,
        hPadding: CGFloat = 16,
        vPadding: CGFloat = 12,
        radius: CGFloat = 8,
        borderColor: UIColor? = nil,
        contentColor: UIColor? = nil,
        disabledContentColor: UIColor? = nil,
        disabledBorderColor: UIColor? = nil
    ) {
        self.viewConfig = viewConfig
        self.vPadding = vPadding
        self.hPadding = hPadding
        self.size = size
        self.radius = radius
        self.borderColor = borderColor
        self.contentColor = contentColor
        self.disabledContentColor = disabledContentColor
        self.disabledBorderColor = disabledBorderColor
    }
    
    var borderColorState: Color {
        let enabledState = Color(borderColor ?? viewConfig.theme.baseColorShade3)
        guard !isEnabled else { return enabledState }
        if let disabledBorderColor {
            return Color(disabledBorderColor)
        }
        return enabledState.opacity(0.6)
    }
    
    func contentColorState(isPressed: Bool) -> Color {
        let color = contentColor ?? viewConfig.theme.baseColor
        let enabledState = isPressed ? Color(color.withAlphaComponent(0.3)) : Color(color)
        guard !isEnabled else { return enabledState }
        if let disabledContentColor {
            return Color(disabledContentColor)
        }
        return enabledState.opacity(0.6)
    }
    
    func makeBody(configuration: Configuration) -> some View {
        buttonContent(configuration: configuration)
            .contentShape(Rectangle())
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .stroke(borderColorState, lineWidth: 1)
            )
            .cornerRadius(radius)
    }
    
    @ViewBuilder
    func buttonContent(configuration: Configuration) -> some View {
        switch size {
        case .compact:
            configuration.label
                .modifier(AmityTextViewModifier(textStyle: .bodyBold(contentColorState(isPressed: configuration.isPressed))))
                .padding(.vertical, vPadding)
                .padding(.horizontal, hPadding)
            
        case .expanded:
            HStack {
                Spacer()
                
                configuration.label
                    .modifier(AmityTextViewModifier(textStyle: .bodyBold(contentColorState(isPressed: configuration.isPressed))))
                    .padding(.vertical, vPadding)
                    .padding(.horizontal, hPadding)
                
                Spacer()
            }
            .contentShape(Rectangle())
        }
    }
}

/// Supports dropdown Button as per Figma.
struct AmityDropDownButtonStyle: ButtonStyle {
    
    private let viewConfig: AmityViewConfigController
    private let isDisabled: Bool
    private let vPadding: CGFloat
    private let hPadding: CGFloat
    private let size: ButtonSize
    private let radius: CGFloat
    
    init(viewConfig: AmityViewConfigController, size: ButtonSize = .expanded, isDisabled: Bool = false, hPadding: CGFloat = 12, vPadding: CGFloat = 12, radius: CGFloat = 8) {
        self.viewConfig = viewConfig
        self.isDisabled = isDisabled
        self.size = size
        self.hPadding = hPadding
        self.vPadding = vPadding
        self.radius = radius
    }
    
    func makeBody(configuration: Configuration) -> some View {
        let isDark = viewConfig.currentStyle == .dark
        buttonContent(configuration: configuration)
            // disabled: bg always fades to 0.3; label fades only in dark
            .opacity(isDisabled ? (isDark ? 0.3 : 1) : 1)
            .background(Color(viewConfig.theme.baseColorShade4).opacity(isDisabled ? 0.3 : 1))
            .disabled(isDisabled)
            .cornerRadius(radius)
    }
    
    @ViewBuilder
    func buttonContent(configuration: Configuration) -> some View {
        let textColor = Color(viewConfig.theme.baseColor)
        
        switch size {
        case .compact:
            HStack {
                configuration.label
                    .modifier(AmityTextViewModifier(textStyle: .body( configuration.isPressed ? textColor.opacity(0.5) : textColor)))
                
                Image(AmityIcon.downArrowIcon.imageResource)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundColor(Color(viewConfig.theme.baseColorShade2))
                    .padding(.leading, 12)
            }
            .padding(.vertical, vPadding)
            .padding(.horizontal, hPadding)
            .contentShape(Rectangle())

        case .expanded:
            HStack {
                configuration.label
                    .modifier(AmityTextViewModifier(textStyle: .body( configuration.isPressed ? textColor.opacity(0.5) : textColor)))
                
                Spacer()
                
                Image(AmityIcon.downArrowIcon.imageResource)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundColor(Color(viewConfig.theme.baseColorShade2))
                    
            }
            .padding(.vertical, vPadding)
            .padding(.horizontal, hPadding)
            .frame(minHeight: 40)
            .contentShape(Rectangle())
        }
    }
}

/// Supports selection Button as per Figma.
struct AmitySelectionButtonStyle: ButtonStyle {
    
    private let viewConfig: AmityViewConfigController
    private let isDisabled: Bool
    private let vPadding: CGFloat
    private let hPadding: CGFloat
    private let size: ButtonSize
    private let radius: CGFloat
    private let alignment: TextAlignment
    
    init(
        viewConfig: AmityViewConfigController,
        size: ButtonSize = .expanded,
        alignment: TextAlignment = .center,
        isDisabled: Bool = false,
        hPadding: CGFloat = 12,
        vPadding: CGFloat = 12,
        radius: CGFloat = 8
    ) {
        self.viewConfig = viewConfig
        self.isDisabled = isDisabled
        self.size = size
        self.hPadding = hPadding
        self.vPadding = vPadding
        self.radius = radius
        self.alignment = alignment
    }
    
    func makeBody(configuration: Configuration) -> some View {
        let isDark = viewConfig.currentStyle == .dark
        buttonContent(configuration: configuration)
            // disabled: bg always fades to 0.3; label fades only in dark
            .opacity(isDisabled ? (isDark ? 0.3 : 1) : 1)
            .background(Color(viewConfig.theme.baseColorShade4).opacity(isDisabled ? 0.3 : 1))
            .disabled(isDisabled)
            .cornerRadius(radius)
    }
    
    @ViewBuilder
    func buttonContent(configuration: Configuration) -> some View {
        let textColor = Color(viewConfig.theme.baseColor)
        
        switch size {
        case .compact:
            configuration.label
                .modifier(AmityTextViewModifier(textStyle: .body( configuration.isPressed ? textColor.opacity(0.5) : textColor)))
                .padding(.vertical, vPadding)
                .padding(.horizontal, hPadding)
        case .expanded:
            HStack {
                if alignment == .center || alignment == .trailing {
                    Spacer()
                }
                
                configuration.label
                    .modifier(AmityTextViewModifier(textStyle: .body( configuration.isPressed ? textColor.opacity(0.5) : textColor)))
                
                if alignment == .center || alignment == .leading {
                    Spacer()
                }
            }
            .padding(.vertical, vPadding)
            .padding(.horizontal, hPadding)
            .frame(minHeight: 40)
            .contentShape(Rectangle())
        }
    }
}
