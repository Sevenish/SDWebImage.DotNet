![License](https://img.shields.io/badge/License-MIT-blue.svg)

# SDWebImage.DotNet

An unofficial .NET binding for [SDWebImage](https://github.com/SDWebImage/SDWebImage), a native image downloader with cache support. Consumers reference the binding project directly.

This project is maintained as a successor to the archived [Drastic.SDWebImage](https://github.com/drasticactions/Drastic.SDWebImage) binding. SDWebImage is a separate upstream project. The project and C# namespaces are named `SDWebImage.DotNet`.

## Native dependency

The `external/SDWebImage` submodule is pinned to the stable SDWebImage **5.21.7** release. The binding remains on .NET 10; this update does not claim .NET 11 compatibility.

To regenerate the ignored XCFramework, use macOS with Xcode and its iOS, macOS, tvOS, and Mac Catalyst SDKs installed, plus the .NET 10 SDK and the iOS/macOS/tvOS workloads for binding builds. Generation was validated with Xcode 26.6 (build 17F113; SDKs 26.5) and .NET SDK 10.0.302.

The repository selects .NET SDK 10.0.301 or a later installed .NET 10 feature band or patch, without rolling forward to .NET 11.

Initialize the pinned native source and build from the repository root:

```sh
git submodule update --init external/SDWebImage
cd src
make xcframework OVERWRITE=1
dotnet build SDWebImage.DotNet/SDWebImage.DotNet.csproj
```

The generator verifies the checked-out native tag and stages the existing iOS device/simulator, macOS, Mac Catalyst, and tvOS device/simulator slices in a temporary directory before installing the result at `src/Frameworks/SDWebImage.xcframework`. That path is ignored by Git. `OVERWRITE=1` is required when it already exists and replaces only that XCFramework, not the rest of `src/Frameworks`.
