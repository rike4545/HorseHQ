//
//  HorseDetailView.swift
//  HorseHQ
//
//  Created by Bryan on 1/5/26.
//


import SwiftUI
import SwiftData

struct HorseDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var horse: Horse

    @State private var tab: Int = 0
    @State private var showEdit = false

    var body: some View {
        VStack(spacing: 0) {
            Picker("", selection: $tab) {
                Text("Overview").tag(0)
                Text("Care").tag(1)
                Text("Health").tag(2)
                Text("Rides").tag(3)
                Text("Expenses").tag(4)
                Text("Docs").tag(5)
                Text("Contacts").tag(6)
            }
            .pickerStyle(.segmented)
            .padding()

            Group {
                switch tab {
                case 0: HorseOverviewTab(horse: horse)
                case 1: HorseCareTab(horse: horse)
                case 2: HorseHealthTab(horse: horse)
                case 3: HorseRidesTab(horse: horse)
                case 4: HorseExpensesTab(horse: horse)
                case 5: HorseDocsTab(horse: horse)
                case 6: HorseContactsTab(horse: horse)
                default: HorseOverviewTab(horse: horse)
                }
            }
        }
        .navigationTitle(horse.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    Button {
                        horse.isFavorite.toggle()
                    } label: {
                        Image(systemName: horse.isFavorite ? "star.fill" : "star")
                    }
                    .accessibilityLabel(horse.isFavorite ? "Remove favorite" : "Mark favorite")

                    Button { showEdit = true } label: { Image(systemName: "pencil") }
                        .accessibilityLabel("Edit horse")
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            AddEditHorseView(horse: horse)
        }
    }
}
