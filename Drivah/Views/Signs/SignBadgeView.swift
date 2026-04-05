//
//  SignBadgeView.swift
//  Drivah
//

import SwiftUI

struct SignBadgeView: View {
    let sign: RoadSign
    var size: CGFloat = 80

    var body: some View {
        // UIImage(named:) returns nil if the image doesn't exist in the asset catalog.
        // This lets us gracefully fall back to a placeholder while images are being added
        // one by one — the app never crashes or shows a broken image.
        if UIImage(named: sign.imageName) != nil {
            Image(sign.imageName)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            placeholder
        }
    }

    // Shown for any sign that doesn't yet have an image in Assets.xcassets.
    // Displays the category colour and the sign's initials so the grid still
    // looks structured while you're adding images.
    private var placeholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.15)
                .fill(sign.category.color.opacity(0.15))
                .frame(width: size, height: size)

            RoundedRectangle(cornerRadius: size * 0.15)
                .strokeBorder(sign.category.color.opacity(0.4), lineWidth: 1.5)
                .frame(width: size, height: size)

            VStack(spacing: 3) {
                Image(systemName: sign.category.icon)
                    .font(.system(size: size * 0.22))
                    .foregroundStyle(sign.category.color)
                Text(initials)
                    .font(.system(size: size * 0.14, weight: .semibold))
                    .foregroundStyle(sign.category.color)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(width: size * 0.8)
            }
        }
    }

    private var initials: String {
        sign.name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 20) {
        ForEach(RoadSign.all) { sign in
            VStack(spacing: 6) {
                SignBadgeView(sign: sign, size: 72)
                Text(sign.name)
                    .font(.caption2)
                    .multilineTextAlignment(.center)
                    .frame(width: 80)
            }
        }
    }
    .padding()
}
