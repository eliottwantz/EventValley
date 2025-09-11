//
//  ArtistPerformancesView.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import SwiftUI

struct ArtistPerformancesView: View {
  @Environment(ArtistViewModel.self) private var artistViewModel
  let artist: Artist

  var body: some View {
    List {
      // MARK: - Artist Detail Header
      Section {
        HStack(spacing: 16) {
          CachedAsyncImage(url: artist.imageUrl) { image in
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
            Text(artist.name)
              .font(.title2).bold()
            Text(artist.genre)
              .font(.subheadline)
              .foregroundStyle(.secondary)
          }
        }
      }

      // MARK: - Performances Section
      Section("Upcoming Performances") {
        if artistViewModel.isLoadingPerformances {
          HStack {
            Spacer()
            ProgressView("Fetching artist performances")
              .transition(.opacity)
            Spacer()
          }
          .listRowBackground(Color.clear)
        } else if let error = artistViewModel.performanceNetworkError {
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
        } else if artistViewModel.artistPerformances.isEmpty {
          ContentUnavailableView {
            Label("No upcoming performances", systemImage: "music.quarternote.3")
          }
        } else {
          ForEach(artistViewModel.artistPerformances) { performance in
            HStack(spacing: 12) {
              // Venue Image
              CachedAsyncImage(url: performance.venue.imageUrl) { image in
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

              VStack(alignment: .leading, spacing: 4) {
                Text(performance.venue.name)
                  .font(.headline)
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
              }
              Spacer()
            }
            .padding(.vertical, 4)
          }
        }
      }
    }
    .listStyle(.insetGrouped)
    .navigationTitle(artist.name)
    .navigationBarTitleDisplayMode(.inline)
    .task { await fetchPerformances() }
  }

  private func fetchPerformances() async {
    let fromDate = Date()
    let toDate = Calendar.current.date(byAdding: .day, value: 14, to: fromDate)!
    let dateRange = DateRange(from: fromDate, to: toDate)
    await artistViewModel.fetchArtistPerformances(artistId: artist.id, dateRange: dateRange)
  }
}

#Preview {
  let artist: Artist = .init(id: 1, name: "The Beatles", genre: "Rock")
  ArtistPerformancesView(artist: artist)
}
