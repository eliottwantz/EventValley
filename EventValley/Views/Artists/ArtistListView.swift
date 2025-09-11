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
    @Bindable var artistViewModel = artistViewModel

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
        } else if artistViewModel.filteredArtists.isEmpty {
          ContentUnavailableView {
            Label("No artists found", systemImage: "music.microphone")
          }
        } else {
          List {
            ForEach(artistViewModel.filteredArtists) { artist in
              NavigationLink(value: artist) {
                HStack(spacing: 12) {
                  CachedAsyncImage(url: artist.imageUrl) { image in
                    image
                      .resizable()
                      .scaledToFill()
                      .frame(width: 80, height: 80)
                      .clipShape(RoundedRectangle(cornerRadius: 12))
                  } placeholder: {
                    RoundedRectangle(cornerRadius: 12)
                      .fill(Color.gray.opacity(0.3))
                      .frame(width: 80, height: 80)
                      .overlay {
                        ProgressView()
                          .scaleEffect(0.7)
                      }
                  }

                  VStack(alignment: .leading, spacing: 2) {
                    Text(artist.name)
                      .font(.headline)
                      .foregroundColor(.primary)

                    Text(artist.genre)
                      .font(.subheadline)
                      .foregroundColor(.secondary)
                  }

                }
                .matchedTransitionSource(id: artist.id, in: namespace)
              }
            }
          }
          .listStyle(.plain)
        }
      }
      .navigationTitle("Artists")
      .searchable(text: $artistViewModel.searchText, prompt: "Search artists or genres")
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Menu {
            Button {
              artistViewModel.selectedGenre = nil
            } label: {
              if artistViewModel.selectedGenre == nil {
                Label("All Genres", systemImage: "checkmark")
              } else {
                Text("All Genres")
              }
            }

            Divider()

            ForEach(artistViewModel.availableGenres, id: \.self) { genre in
              Button {
                artistViewModel.selectedGenre = genre
              } label: {
                if artistViewModel.selectedGenre == genre {
                  Label(genre, systemImage: "checkmark")
                } else {
                  Text(genre)
                }
              }
            }
          } label: {
            Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
          }
        }
      }
      .navigationDestination(for: Artist.self) { artist in
        ArtistPerformancesView(artist: artist)
          .navigationTransition(.zoom(sourceID: artist.id, in: namespace))
      }
      .task {
        guard !artistViewModel.hasDoneInitialFetch else { return }
        await artistViewModel.fetchArtists()
        artistViewModel.hasDoneInitialFetch = true
      }
    }
  }
}

#Preview {
  ArtistListView()
}
