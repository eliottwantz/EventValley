//
//  ContentView.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import SwiftUI

struct ContentView: View {
  @Environment(ArtistViewModel.self) private var artistViewModel

  var body: some View {
    @Bindable var artistViewModel = artistViewModel

    NavigationSplitView {
      if !artistViewModel.artists.isEmpty {
        List(artistViewModel.artists, selection: $artistViewModel.selectedArtist) { artist in
          NavigationLink(value: artist) {
            Text(artist.name)
          }
        }
        //        .navigationDestination(
        //          for: Artist.self,
        //          destination: { artist in
        //            Text("Performances for \(artist.name)")
        //              .font(.largeTitle)
        //            PerformanceDetailView()
        //          }
        //        )
        .refreshable {
          await artistViewModel.fetchArtists()
        }
      } else if artistViewModel.isLoading {
        ProgressView("Fetching artists...")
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
      } else {
        ContentUnavailableView {
          Label("No artists found", systemImage: "music.microphone")
        } description: {
          VStack {
            Text("The server did not return any artists")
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
      }

    } detail: {
      if let artist = artistViewModel.selectedArtist {
        VStack {
          Text(artist.name)
            .font(.largeTitle)
        }
        .navigationTitle("Performances")
      } else {
        Text("Select an artist")
          .foregroundColor(.secondary)
      }

    }
    .task {
      await artistViewModel.fetchArtists()
    }
  }
}

#Preview {
  ContentView()
}
