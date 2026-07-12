import SwiftUI

struct SettingsView: View {
    @AppStorage("snoozi.reminder.enabled") private var reminderEnabled = false
    @AppStorage("snoozi.reminder.hour") private var reminderHour = 21
    @AppStorage("snoozi.reminder.minute") private var reminderMinute = 30

    @Environment(\.dismiss) private var dismiss

    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                var comps = DateComponents()
                comps.hour = reminderHour
                comps.minute = reminderMinute
                return Calendar.current.date(from: comps) ?? Date()
            },
            set: { newDate in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                reminderHour = comps.hour ?? 21
                reminderMinute = comps.minute ?? 30
                if reminderEnabled {
                    NotificationManager.shared.scheduleReminder(hour: reminderHour, minute: reminderMinute)
                }
            }
        )
    }

    var body: some View {
        NavigationView {
            Form {
                Section {
                    Toggle("Bedtime reminder", isOn: $reminderEnabled)
                        .onChange(of: reminderEnabled) { isOn in
                            if isOn {
                                NotificationManager.shared.requestAuthorizationIfNeeded { granted in
                                    if granted {
                                        NotificationManager.shared.scheduleReminder(hour: reminderHour, minute: reminderMinute)
                                    } else {
                                        reminderEnabled = false
                                    }
                                }
                            } else {
                                NotificationManager.shared.cancelReminder()
                            }
                        }

                    if reminderEnabled {
                        DatePicker("Remind me at", selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                } footer: {
                    Text("A gentle nudge at bedtime. Turn it off any time.")
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
