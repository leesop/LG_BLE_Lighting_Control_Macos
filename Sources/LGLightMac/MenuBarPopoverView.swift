import SwiftUI

struct MenuBarPopoverView: View {
    @EnvironmentObject private var bluetooth: LightBluetoothManager

    private let columnWidth: CGFloat = 52
    private let powerRowHeight: CGFloat = 48
    private let brightnessTrackLength: CGFloat = 132
    private let outerPadding: CGFloat = 5
    private let panelCornerRadius: CGFloat = 8

    var body: some View {
        VStack(spacing: 0) {
            Button {
                bluetooth.isPowerOn.toggle()
                bluetooth.applyBrightness()
            } label: {
                Image(systemName: bluetooth.isPowerOn ? "lightbulb.fill" : "lightbulb.slash")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(bluetooth.isPowerOn ? .yellow : Color(NSColor.secondaryLabelColor))
                    .frame(width: columnWidth, height: powerRowHeight)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .modifier(FocusableFalseIfAvailable())
            .accessibilityLabel(L10n.Popover.powerA11y)
            .accessibilityHint(bluetooth.isPowerOn ? L10n.Popover.powerOnHint : L10n.Popover.powerOffHint)

            Divider()
                .padding(.horizontal, 3)

            VStack(spacing: 10) {
                Image(systemName: "sun.max.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(NSColor.secondaryLabelColor))

                ZStack {
                    Slider(
                        value: Binding(
                            get: { bluetooth.brightnessPercent },
                            set: { newValue in
                                bluetooth.brightnessPercent = newValue
                                if bluetooth.isPowerOn {
                                    bluetooth.applyBrightness()
                                }
                            }
                        ),
                        in: 0 ... 100,
                        step: 1
                    )
                    .rotationEffect(.degrees(-90))
                    .controlSize(.large)
                    .frame(width: brightnessTrackLength, height: 28)
                    .disabled(!bluetooth.isPowerOn)
                    .modifier(FocusableFalseIfAvailable())
                }
                .frame(width: columnWidth, height: brightnessTrackLength + 8)
                .accessibilityLabel(L10n.Popover.brightnessA11y)
            }
            .padding(.vertical, 12)
            .frame(width: columnWidth)
        }
        .frame(width: columnWidth)
        .background(PanelBackground(cornerRadius: panelCornerRadius))
        .padding(outerPadding)
        .modifier(FocusableFalseIfAvailable())
        .modifier(FocusEffectDisabledIfAvailable())
    }
}

private struct PanelBackground: View {
    let cornerRadius: CGFloat

    var body: some View {
        Group {
            if #available(macOS 12.0, *) {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.thickMaterial)
            } else {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color(NSColor.windowBackgroundColor).opacity(0.94))
            }
        }
    }
}

/// `focusable`은 macOS 12+.
private struct FocusableFalseIfAvailable: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 12.0, *) {
            content.focusable(false)
        } else {
            content
        }
    }
}

private struct FocusEffectDisabledIfAvailable: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 14.0, *) {
            content.focusEffectDisabled()
        } else {
            content
        }
    }
}
