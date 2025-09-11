//
//  VenuePerformancesView.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import SwiftUI

struct VenuePerformancesView: View {
  @Environment(VenueViewModel.self) private var venueViewModel
  let venue: Venue

  var body: some View {
    List {
      // MARK: - Venue Detail Header
      Section {
        HStack(spacing: 16) {
          CachedAsyncImage(url: venue.imageUrl) { image in
            image
              .resizable()
              .scaledToFill()
              .frame(width: 120, height: 120)
              .clipShape(RoundedRectangle(cornerRadius: 12))
          } placeholder: {
            RoundedRectangle(cornerRadius: 12)
              .fill(Color.gray.opacity(0.25))
              .frame(width: 120, height: 120)
              .overlay { ProgressView() }
          }

          VStack(alignment: .leading, spacing: 6) {
            Text(venue.name)
              .font(.title2).bold()
          }
        }
      }

      // MARK: - Performances Section
      Section("Upcoming Performances") {
        if venueViewModel.isLoadingPerformances {
          HStack {
            Spacer()
            ProgressView("Fetching venue performances")
              .transition(.opacity)
            Spacer()
          }
          .listRowBackground(Color.clear)
        } else if let error = venueViewModel.performanceNetworkError {
          ContentUnavailableView {
            Label("Error", systemImage: "exclamationmark.triangle")
          } description: {
            VStack {
              Text("There was an error fetching performances")
              Text(error.uiError)
                .font(.caption)
                .foregroundStyle(.secondary)
            }
          } actions: {
            Button("Retry") {
              Task { await fetchPerformances() }
            }
          }
        } else if venueViewModel.venuePerformances.isEmpty {
          ContentUnavailableView {
            Label("No upcoming performances", systemImage: "music.quarternote.3")
          }
        } else {
          ForEach(venueViewModel.venuePerformances) { performance in
            HStack(spacing: 12) {
              // Artist Image
              CachedAsyncImage(url: performance.artist.imageUrl) { image in
                image
                  .resizable()
                  .scaledToFill()
                  .frame(width: 60, height: 60)
                  .clipShape(RoundedRectangle(cornerRadius: 8))
              } placeholder: {
                RoundedRectangle(cornerRadius: 8)
                  .fill(Color.gray.opacity(0.3))
                  .frame(width: 60, height: 60)
                  .overlay { ProgressView() }
              }

              VStack(alignment: .leading, spacing: 1) {
                Text(performance.artist.name)
                  .font(.headline)
                Text(performance.artist.genre)
                  .font(.caption)
                  .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                  HStack(spacing: 4) {
                    Image(systemName: "calendar")
                      .foregroundStyle(.secondary)
                      .font(.caption)
                    Text(performance.date.formatted(date: .abbreviated, time: .omitted))
                      .font(.caption)
                      .foregroundStyle(.secondary)
                  }
                  .padding(.horizontal, 8)
                  .padding(.vertical, 4)
                  .background(.secondary.opacity(0.15))
                  .clipShape(Capsule())

                  HStack(spacing: 4) {
                    Image(systemName: "clock")
                      .foregroundStyle(.secondary)
                      .font(.caption)
                    Text(performance.date.formatted(date: .omitted, time: .shortened))
                      .font(.caption)
                      .foregroundStyle(.secondary)
                  }
                  .padding(.horizontal, 8)
                  .padding(.vertical, 4)
                  .background(.secondary.opacity(0.15))
                  .clipShape(Capsule())
                }
                .padding(.top, 3)
              }
              Spacer()
            }
            .padding(.vertical, 4)
          }
        }
      }
    }
    .listStyle(.insetGrouped)
    .navigationTitle(venue.name)
    .navigationBarTitleDisplayMode(.inline)
    .task { await fetchPerformances() }
  }

  private func fetchPerformances() async {
    let fromDate = Date()
    let toDate = Calendar.current.date(byAdding: .day, value: 14, to: fromDate)!
    let dateRange = DateRange(from: fromDate, to: toDate)
    await venueViewModel.fetchVenuePerformances(venueId: venue.id, dateRange: dateRange)
  }
}

#Preview {
  let venue: Venue = .init(id: 1, name: "Madison Square Garden", sortId: 1)
  VenuePerformancesView(venue: venue)
}
