//
//  ContentView.swift
//  ImagePlayGround
//
//  Created by Sameer  on 12/08/25.
//

import SwiftUI
import PhotosUI
import ImagePlayground

struct ContentView: View {
    
    @Environment(\.supportsImagePlayground) var supportsImagePlayground
    @State private var promt: String = ""
    
    @State private var showImagePlayground: Bool = false
    
    @State private var avatarImage: Image?
    @State private var pickerImage: PhotosPickerItem?
    
    var body: some View {
        VStack {
            imagePicker
            if supportsImagePlayground {
                playgroundArea
            }
            Spacer()
        }
        .imagePlaygroundSheet(isPresented: $showImagePlayground,
                              concept: promt,
                              sourceImage: avatarImage,
                              onCompletion: { url in
            if let data = try? Data(contentsOf: url) {
                if let image = UIImage(data: data) {
                    avatarImage = Image(uiImage: image)
                }
            }
        },
                              onCancellation: {
            promt = ""
        })
        .onChange(of: pickerImage) { _, _ in
            Task {
                if let pickerImage,
                   let data = try? await pickerImage.loadTransferable(type: Data.self) {
                    if let image = UIImage(data: data) {
                        avatarImage = Image(uiImage: image)
                    }
                }
            }
        }
    }
}

extension ContentView {
    private var imagePicker: some View {
        ZStack {
            PhotosPicker(selection: $pickerImage) {
                (avatarImage ?? Image(systemName: "person.circle.fill"))
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 200, height: 200)
                    .foregroundStyle(.mint.opacity(0.8))
                    .clipShape(Circle())
            }
        }
        .padding(30)
    }
    
    private var playgroundArea: some View {
        VStack(spacing: 20) {
            TextField("Enter your prompt here....", text: $promt)
                .font(.title3)
                .padding()
                .background(.gray.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.horizontal)
            
            Button("Generate", systemImage: "sparkles") {
                showImagePlayground.toggle()
            }
            .padding()
            .foregroundStyle(.mint)
            .fontWeight(.bold)
            .background(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(.mint, lineWidth: 3)
            )
        }
    }
}

#Preview {
    ContentView()
}
