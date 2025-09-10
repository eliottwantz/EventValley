//
//  ArtistListView.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import SwiftUI

struct ArtistListView: View {
  @Environment(ArtistViewModel.self) private var artistViewModel
  @Namespace private var namespace

  var body: some View {
    NavigationStack {
      VStack {
        if artistViewModel.isLoading {
          ProgressView("Fetching artists")
            .transition(.opacity)
        } else if let error = artistViewModel.error {
          ContentUnavailableView {
            Label("Error", systemImage: "exclamationmark.triangle")
          } description: {
            VStack {
              Text("There was an error fetching artists")
              Text(error.uiError)
            }
          } actions: {
            VStack {
              Button("Retry") {
                Task {
                  await artistViewModel.fetchArtists()
                }
              }
            }
          }
        } else if artistViewModel.artists.isEmpty {
          ContentUnavailableView {
            Label("No artists found", systemImage: "music.microphone")
          }
        } else {
          List {
            ForEach(artistViewModel.artists) { artist in
              NavigationLink(value: artist) {
                Button {
                  artistViewModel.selectedArtist = artist
                } label: {
                  Text(artist.name)
                }
                .matchedTransitionSource(id: artist.id, in: namespace)
              }
            }
          }
          .refreshable {
            await artistViewModel.fetchArtists()
          }
        }
      }
      .navigationDestination(for: Artist.self) { artist in
        ArtistPerformancesView(artist: artist)
          .navigationTransition(.zoom(sourceID: artist.id, in: namespace))
      }
      .navigationTitle("Artists")
      .task {
        await artistViewModel.fetchArtists()
      }
    }
  }
}

#Preview {
  ArtistListView()
}
