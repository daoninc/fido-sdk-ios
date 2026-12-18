//
//  FaceCustomView.swift
//  SDKDemo
//
//  Copyright © 2025 Daon. All rights reserved.
//

import SwiftUI

#Preview {
    if #available(iOS 15.0, *) {
        FaceCustomView(model: FaceViewModel(context: nil))
    } else {
        // Fallback on earlier versions
    }
}

@available(iOS 15.0, *)
struct FaceCustomView: View {
    @ObservedObject var model : FaceViewModel
    @Environment(\.layoutDirection) private var layoutDirection
    private let maskColor = Color.black.opacity(0.5)
    private let sideControlsWidth: CGFloat = 160

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let guideWidth = size.height * Oval.widthToHeightRatio

            // Use side controls only when the guide can stay centered at full height.
            if size.width > size.height && size.width >= guideWidth + 2 * sideControlsWidth {
                let insets = geometry.safeAreaInsets
                let leftInset = layoutDirection == .leftToRight ? insets.leading : insets.trailing
                let guideArea = CGRect(origin: CGPoint(x: leftInset, y: insets.top), size: size)

                // Dim the entire preview while keeping the guide and controls inside the safe area.
                Color.clear
                    .background {
                        guide(Oval(maxHeight: size.height, guideArea: guideArea))
                            .environment(\.layoutDirection, .leftToRight)
                            .ignoresSafeArea(.container)
                    }
                    .overlay(alignment: .trailing) {
                        controls(stackButtons: true)
                            .controlSize(.large)
                            .padding(12)
                            .frame(width: sideControlsWidth, height: size.height)
                    }
                    .overlay(alignment: .topLeading) {
                        cancelButton.padding(16)
                    }
            } else {
                VStack(spacing: 0) {
                    HStack {
                        cancelButton
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 32)
                    .padding(.bottom, 16)
                    .background(maskColor)

                    guide(Oval(maxHeight: size.height * 0.6))

                    controls(stackButtons: false)
                        .padding(16)
                        .frame(maxWidth: .infinity, minHeight: 120)
                        .background(model.buttons ? Color.black.opacity(0.9) : maskColor)
                        .layoutPriority(1)
                }
            }
        }
    }

    private func guide(_ oval: Oval) -> some View {
        OvalMask(oval: oval)
            .fill(maskColor, style: FillStyle(eoFill: true))
            .overlay(oval.stroke(model.color, lineWidth: 4))
    }

    private var cancelButton: some View {
        Button {
            model.cancel()
        } label: {
            Image(systemName: "xmark")
                .imageScale(.large)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.roundedRectangle)
        .disabled(model.busy)
    }

    @ViewBuilder
    private func controls(stackButtons: Bool) -> some View {
        if model.buttons {
            switch model.state {
            case .start:
                Button("Start") {
                    model.start()
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.roundedRectangle)

            case .confirm:
                if stackButtons {
                    VStack(spacing: 12) {
                        confirmationButtons
                    }
                } else {
                    HStack {
                        confirmationButtons
                    }
                }

            case .error:
                // Keep Retry on screen when a long capture error wraps in the narrow column.
                errorControls(fillsAvailableHeight: stackButtons)
            }
        } else if model.busy {
            ProgressView()
                .tint(.white)
                .controlSize(.large)
        } else {
            Text(model.message)
                .foregroundColor(.white)
                .lineLimit(3)
                .multilineTextAlignment(.center)
                .padding(8)
                .frame(maxWidth: 300, minHeight: 60)
                .background(.black.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private var errorText: some View {
        Text(model.error)
            .foregroundColor(.red)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }

    private var retryButton: some View {
        Button("Retry") {
            model.retry()
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle)
    }

    @ViewBuilder
    private func errorControls(fillsAvailableHeight: Bool) -> some View {
        if fillsAvailableHeight {
            VStack(spacing: 12) {
                Color.clear
                    .frame(maxHeight: .infinity)
                    .overlay {
                        GeometryReader { proxy in
                            ScrollView {
                                errorText
                                    .frame(width: proxy.size.width)
                                    .frame(minHeight: proxy.size.height, alignment: .center)
                            }
                        }
                    }

                retryButton
                    .layoutPriority(1)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            VStack(spacing: 12) {
                ScrollView {
                    errorText
                }
                .frame(maxHeight: 120)

                retryButton
            }
        }
    }

    @ViewBuilder
    private var confirmationButtons: some View {
        Button("Confirm") {
            model.confirm()
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle)

        Button("Retry") {
            model.retry()
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.roundedRectangle)
    }
}

private struct OvalMask: Shape {
    let oval: Oval

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addPath(Rectangle().path(in: rect))
            path.addPath(oval.path(in: rect))
        }
    }
}

private struct Oval: Shape {
    static let widthToHeightRatio: CGFloat = 3.0 / 4.0

    let maxHeight: CGFloat
    var guideArea: CGRect?

    func path(in rect: CGRect) -> Path {
        let guideBounds = guideArea ?? rect
        let verticalInset: CGFloat = 12
        let availableWidth = guideBounds.width - 2 * 20
        let availableHeight = min(maxHeight, guideBounds.height - 2 * verticalInset)
        guard availableWidth > 0, availableHeight > 0 else {
            return Path()
        }

        // Keep a portrait aspect ratio even in wide capture sheets.
        let ovalHeight = min(availableHeight, availableWidth / Self.widthToHeightRatio)
        let ovalWidth = ovalHeight * Self.widthToHeightRatio
        let ovalRect = CGRect(x: guideBounds.midX - ovalWidth / 2,
                              y: guideBounds.minY + verticalInset,
                              width: ovalWidth,
                              height: ovalHeight)
        return Path(ellipseIn: ovalRect)
    }
}
