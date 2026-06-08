import SwiftUI
import PhotosUI

struct AddGarmentFlow: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var pro: ProStore
    @Environment(\.dismiss) private var dismiss
    enum Phase { case pick, processing, confirm, confirmOutfit }
    @State private var phase: Phase = .pick
    @State private var pickedSingle: PhotosPickerItem?
    @State private var pickedOutfit: PhotosPickerItem?
    @State private var cutout: UIImage?
    @State private var draft: Garment?
    @State private var outfitItems: [Garment] = []
    @State private var sourceImage: UIImage?
    @State private var error: String?
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.canvas.ignoresSafeArea()
                switch phase {
                case .pick: pickView
                case .processing: processingView
                case .confirm: confirmView
                case .confirmOutfit: confirmOutfitView
                }
            }
            .navigationTitle("Add clothes").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .onChange(of: pickedSingle) { _, item in if let item { Task { await handleSingle(item) } } }
        .onChange(of: pickedOutfit) { _, item in if let item { Task { await handleOutfit(item) } } }
    }

    private var pickView: some View {
        VStack(spacing: 18) {
            Spacer()
            ZStack { Circle().fill(Theme.accentSoft).frame(width: 120, height: 120); Image(systemName: "camera.fill").font(.system(size: 44)).foregroundStyle(Theme.accent) }
            Text("Add to your closet").font(.system(size: 19, weight: .bold)).foregroundStyle(Theme.textHi)
            Text("Wearly removes the background and tags each piece for you.").font(.subheadline).foregroundStyle(Theme.textMid).multilineTextAlignment(.center).padding(.horizontal, 36)
            if let e = error { Text(e).font(.footnote).foregroundStyle(Theme.warning).padding(.horizontal, 30).multilineTextAlignment(.center) }
            Spacer()
            VStack(spacing: 10) {
                PhotosPicker(selection: $pickedSingle, matching: .images) {
                    Label("Add one item", systemImage: "tshirt").font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 54).background(Theme.accent, in: RoundedRectangle(cornerRadius: 16))
                }
                if pro.isPro {
                    PhotosPicker(selection: $pickedOutfit, matching: .images) { snapOutfitLabel }
                } else {
                    Button { showPaywall = true } label: { snapOutfitLabel }.buttonStyle(.plain)
                }
            }.padding(.horizontal, 24).padding(.bottom, 28)
        }
    }
    private var snapOutfitLabel: some View {
        HStack(spacing: 6) {
            Label("Snap a full outfit", systemImage: "wand.and.stars").font(.system(size: 16, weight: .semibold))
            if !pro.isPro { Text("PRO").font(.system(size: 9, weight: .bold)).foregroundStyle(.white).padding(.horizontal, 5).padding(.vertical, 2).background(Theme.accent, in: Capsule()) }
        }
        .foregroundStyle(Theme.accent).frame(maxWidth: .infinity).frame(height: 50)
        .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 16))
    }

    private var processingView: some View {
        VStack(spacing: 18) {
            Spacer()
            if let c = cutout { Image(uiImage: c).resizable().scaledToFit().frame(height: 200).padding().background(Theme.surface, in: RoundedRectangle(cornerRadius: 18)) }
            ProgressView().tint(Theme.accent)
            Text("Recognizing & tagging…").font(.subheadline).foregroundStyle(Theme.textMid)
            Spacer()
        }
    }

    private var confirmView: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let c = cutout { Image(uiImage: c).resizable().scaledToFit().frame(height: 200).frame(maxWidth: .infinity).padding(12).background(Theme.canvas, in: RoundedRectangle(cornerRadius: 16)) }
                if draft != nil {
                    HStack(spacing: 8) { Image(systemName: "sparkles").foregroundStyle(Theme.accent); Text("Wearly tagged this — edit anything.").font(.system(size: 13)).foregroundStyle(Theme.textMid); Spacer() }
                    VStack(spacing: 0) {
                        field("Name", text: Binding(get: { draft?.name ?? "" }, set: { draft?.name = $0 }))
                        Divider().overlay(Theme.hairline)
                        catPicker
                        Divider().overlay(Theme.hairline)
                        warmthRow
                    }.card(padding: 6)
                }
            }.padding(16).padding(.bottom, 90)
        }
        .safeAreaInset(edge: .bottom) {
            Button("Add to closet") { commitSingle() }.buttonStyle(PrimaryButtonStyle()).padding(.horizontal, 16).padding(.vertical, 10).background(Theme.canvas)
        }
    }

    private var confirmOutfitView: some View {
        ScrollView {
            VStack(spacing: 14) {
                if let s = sourceImage { Image(uiImage: s).resizable().scaledToFit().frame(height: 180).frame(maxWidth: .infinity).clipShape(RoundedRectangle(cornerRadius: 16)) }
                HStack(spacing: 8) { Image(systemName: "wand.and.stars").foregroundStyle(Theme.accent); Text("Found \(outfitItems.count) pieces — add the ones you own.").font(.system(size: 13)).foregroundStyle(Theme.textMid); Spacer() }
                ForEach(outfitItems) { g in
                    HStack(spacing: 12) {
                        Image(systemName: g.category.symbol).font(.system(size: 16)).foregroundStyle(Theme.accent).frame(width: 30)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(g.name).font(.system(size: 15, weight: .medium)).foregroundStyle(Theme.textHi)
                            Text("\(g.category.label) · \(g.color)").font(.system(size: 12)).foregroundStyle(Theme.textLow)
                        }
                        Spacer()
                        Button { outfitItems.removeAll { $0.id == g.id } } label: { Image(systemName: "minus.circle").foregroundStyle(Theme.textLow) }
                    }.card(padding: 12)
                }
            }.padding(16).padding(.bottom, 90)
        }
        .safeAreaInset(edge: .bottom) {
            Button("Add \(outfitItems.count) to closet") { commitOutfit() }.buttonStyle(PrimaryButtonStyle()).disabled(outfitItems.isEmpty).padding(.horizontal, 16).padding(.vertical, 10).background(Theme.canvas)
        }
    }

    private var catPicker: some View {
        HStack { Text("Category").font(.system(size: 14)).foregroundStyle(Theme.textMid); Spacer()
            Picker("", selection: Binding(get: { draft?.category ?? .top }, set: { draft?.category = $0 })) {
                ForEach(Category.allCases, id: \.self) { Text($0.label).tag($0) }
            }.tint(Theme.accent)
        }.padding(.horizontal, 12).padding(.vertical, 8)
    }
    private var warmthRow: some View {
        HStack { Text("Warmth").font(.system(size: 14)).foregroundStyle(Theme.textMid); Spacer()
            Stepper(value: Binding(get: { draft?.warmth ?? 3 }, set: { draft?.warmth = $0 }), in: 1...5) { Text("\(draft?.warmth ?? 3)/5").font(.system(size: 14, weight: .medium)) }.tint(Theme.accent)
        }.padding(.horizontal, 12).padding(.vertical, 6)
    }
    private func field(_ label: String, text: Binding<String>) -> some View {
        HStack { Text(label).font(.system(size: 14)).foregroundStyle(Theme.textMid); Spacer(); TextField(label, text: text).multilineTextAlignment(.trailing).font(.system(size: 14, weight: .medium)) }.padding(.horizontal, 12).padding(.vertical, 13)
    }

    private func loadImage(_ item: PhotosPickerItem) async -> UIImage? {
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        return UIImage(data: data)
    }
    private func handleSingle(_ item: PhotosPickerItem) async {
        error = nil
        guard let img = await loadImage(item) else { error = "Couldn't load that photo."; return }
        phase = .processing
        let lifted = Cutout.lift(img); cutout = lifted
        do { var g = try await WearlyAPI.tag(lifted); g.imageName = UUID().uuidString; draft = g; phase = .confirm }
        catch { self.error = (error as? APIError)?.errorDescription ?? "Couldn't tag that. Try another photo."; phase = .pick; pickedSingle = nil }
    }
    private func handleOutfit(_ item: PhotosPickerItem) async {
        error = nil
        guard let img = await loadImage(item) else { error = "Couldn't load that photo."; return }
        sourceImage = img; cutout = nil; phase = .processing
        do {
            let items = try await WearlyAPI.breakdown(img)
            if items.isEmpty { error = "Couldn't spot any clothes. Try a clearer photo."; phase = .pick; pickedOutfit = nil; return }
            outfitItems = items; phase = .confirmOutfit
        } catch { self.error = (error as? APIError)?.errorDescription ?? "Couldn't read that outfit."; phase = .pick; pickedOutfit = nil }
    }
    private func commitSingle() {
        guard var g = draft, let img = cutout else { return }
        ImageStore.save(img, name: g.imageName); store.addGarment(g); dismiss()
    }
    private func commitOutfit() {
        for g in outfitItems {
            if let src = sourceImage { ImageStore.save(src, name: g.imageName) }   // source photo until re-shot individually
            store.addGarment(g)
        }
        dismiss()
    }
}
