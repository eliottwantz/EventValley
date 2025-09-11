//
//  VenueListView.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import SwiftUI

struct VenueListView: View {
  @Environment(VenueViewModel.self) private var venueViewModel
  @Namespace private var namespace

  var body: some View {
    @Bindable var venueViewModel = venueViewModel

    NavigationStack {
      VStack {
        if venueViewModel.isLoading {
          ProgressView("Fetching venues")
            .transition(.opacity)
        } else if let error = venueViewModel.error {
          ContentUnavailableView {
            Label("Error", systemImage: "exclamationmark.triangle")
          } description: {
            VStack {
              Text("There was an error fetching venues")
              Text(error.uiError)
            }
          } actions: {
            VStack {
              Button("Retry") {
                Task {
                  await venueViewModel.fetchVenues()
                }
              }
            }
          }
        } else if venueViewModel.filteredVenues.isEmpty {
          ContentUnavailableView {
            Label("No venues found", systemImage: "mappin.and.ellipse")
          }
        } else {
          List {
            ForEach(venueViewModel.filteredVenues) { venue in
              NavigationLink(value: venue) {
                HStack(spacing: 12) {
                  CachedAsyncImage(url: venue.imageUrl) { image in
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
                    Text(venue.name)
                      .font(.headline)
                      .foregroundColor(.primary)
                  }

                }
                .matchedTransitionSource(id: venue.id, in: namespace)
              }
            }
          }
          .listStyle(.plain)
        }
      }
      .navigationTitle("Venues")
      .searchable(text: $venueViewModel.searchText, prompt: "Search venues")
      .navigationDestination(for: Venue.self) { venue in
        VenuePerformancesView(venue: venue)
          .navigationTransition(.zoom(sourceID: venue.id, in: namespace))
      }
      .task {
        guard !venueViewModel.hasDoneInitialFetch else { return }
        await venueViewModel.fetchVenues()
        venueViewModel.hasDoneInitialFetch = true
      }
    }
  }
}

#Preview {
  VenueListView()
}
