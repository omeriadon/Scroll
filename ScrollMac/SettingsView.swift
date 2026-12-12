import Luminare
import SwiftUI

struct SettingsView: View {
	@Environment(MacHostManager.self) private var hostManager
	@State private var showNameAlert = false
	@State private var editingName: String = ""

	var body: some View {
		@Bindable var hostManager = hostManager

		LuminarePane {
			LuminareSection("This Mac") {
				LuminareButton {
					HStack {
						Label("Name", systemImage: "macbook")
						Text(hostManager.macName)
							.foregroundStyle(.secondary)
						Spacer()
					}
				} content: {
					Text("Rename", comment: "Button to change Mac Name")
						.luminarePopover(
							isPresented: $showNameAlert,
							arrowEdge: .top,
							shouldHideAnchor: false,
							shouldAnimate: true
						) {
							LuminarePane {
								LuminareSection {
									TextField("Name", text: $editingName)
									HStack {
										Button("Cancel", role: .cancel) {}
										Button("Save") {
											let trimmed = editingName.trimmingCharacters(in: .whitespacesAndNewlines)
											if !trimmed.isEmpty {
												hostManager.macName = trimmed
											}
										}
									}
								}
								.luminareSheetClosesOnDefocus(true)
							}
						}
				} action: {
					editingName = hostManager.macName
					showNameAlert = true
				}
				.luminareRoundingBehavior(topTrailing: true)

				LuminareCompose {
					Text(hostManager.connectionStatus)
				} label: {
					Text("Status")
				}

				LuminareToggle("Enable scrolling", isOn: $hostManager.isScrollingEnabled)
			}

			LuminareSection("Paired Device") {
				if let device = hostManager.approvedDevices.first {
					HStack {
						VStack(alignment: .leading) {
							Text(device.name)
								.font(.body)
							Text(formatLastSeen(device.lastSeen))
								.font(.caption)
								.foregroundStyle(.secondary)
						}
						Spacer()
						Button("Unpair", role: .destructive) {
							hostManager.unpairDevice(device)
						}
						.buttonStyle(.bordered)
					}
				} else {
					Text("No device paired")
						.foregroundStyle(.secondary)
						.italic()
				}
			}

			LuminareSection("Accessibility") {
				LuminareCompose {
					Text(hostManager.isAccessibilityTrusted ? "Granted" : "Not granted")
						.foregroundStyle(hostManager.isAccessibilityTrusted ? Color.secondary : Color.red)
				} label: {
					Text("Permission")
				}

				HStack(spacing: 4) {
					Button {
						hostManager.refreshAccessibilityState()
					} label: {
						Text("Refresh")
					}
					.luminareRoundingBehavior(bottomLeading: true)

					Button {
						hostManager.openAccessibilitySettings()
					} label: {
						Text("Open Accessibility Settings")
					}
					.luminareRoundingBehavior(bottomTrailing: true)
				}
			}
		} header: {
			Label("Scroll Settings", systemImage: "scroll")
				.font(.title)
				.padding(.top, -15)
//				.offset(x: 0, y: -15)
		}
	}

	private func formatLastSeen(_ date: Date) -> String {
		let interval = Date().timeIntervalSince(date)
		if interval < 60 {
			return "Just now"
		} else if interval < 3600 {
			let minutes = Int(interval / 60)
			return "\(minutes) min ago"
		} else {
			return date.formatted(.relative(presentation: .named))
		}
	}
}

struct HideScrollIndicators: NSViewRepresentable {
	func makeNSView(context _: Context) -> NSView {
		let view = NSView()
		DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
			hideScrollers(in: view.window?.contentView)
		}
		return view
	}

	func updateNSView(_: NSView, context _: Context) {}

	private func hideScrollers(in view: NSView?) {
		guard let view else { return }
		if let scrollView = view as? NSScrollView {
			scrollView.verticalScroller?.isHidden = true
			scrollView.horizontalScroller?.isHidden = true
		}
		for subview in view.subviews {
			hideScrollers(in: subview)
		}
	}
}
