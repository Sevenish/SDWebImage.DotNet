XBUILD=xcodebuild
ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
PROJECT_ROOT=$(ROOT)/../external/SDWebImage
PROJECT=$(PROJECT_ROOT)/SDWebImage.xcodeproj
BUILD_ROOT=$(PROJECT_ROOT)/build
TARGET_IOS=SDWebImage
TARGET_MAC=SDWebImage
TARGET_TVOS=SDWebImage
PROJECTNAME=SDWebImage
OUTPUT=$(ROOT)/Build
FRAMEWORK_PATH=Products/Library/Frameworks/SDWebImage.framework
BINDING_PROJECT_IOS=$(ROOT)/SDWebImage.Binding/SDWebImage.Binding
BINDING_PROJECT_MACOS=$(ROOT)/SDWebImage.Binding/SDWebImage.Binding.Mac
FRAMEWORKS=$(ROOT)/Frameworks
FRAMEWORKS_IOS=$(ROOT)/Frameworks/ios
FRAMEWORKS_MAC=$(ROOT)/Frameworks/mac
FRAMEWORKS_TVOS=$(ROOT)/Frameworks/tvos
IOS_SDK=iphoneos18.0
MAC_SDK=macosx15.0

.PHONY: all build pack iossimulator iosdevice maccatalyst tvossimulator tvosdevice mac xcframework dotnet nuget sharpie_ios sharpie_mac

all: xcframework dotnet

build: xcframework dotnet

pack: build nuget

iossimulator:
	$(XBUILD) archive ONLY_ACTIVE_ARCH=NO -project $(PROJECT) -scheme $(TARGET_IOS) -destination "generic/platform=iOS Simulator" -archivePath $(BUILD_ROOT)/simulator.xcarchive -sdk iphonesimulator SKIP_INSTALL=NO BUILD_LIBRARY_FOR_DISTRIBUTION=YES

iosdevice:
	$(XBUILD) archive ONLY_ACTIVE_ARCH=NO -project $(PROJECT) -scheme $(TARGET_IOS) -destination "generic/platform=iOS" -archivePath $(BUILD_ROOT)/iOS.xcarchive -sdk iphoneos SKIP_INSTALL=NO BUILD_LIBRARY_FOR_DISTRIBUTION=YES

maccatalyst:
	$(XBUILD) archive ONLY_ACTIVE_ARCH=NO -project $(PROJECT) -scheme $(TARGET_IOS) -destination "generic/platform=macOS,variant=Mac Catalyst,name=Any Mac" -archivePath $(BUILD_ROOT)/catalyst.xcarchive SKIP_INSTALL=NO BUILD_LIBRARY_FOR_DISTRIBUTION=YES

tvossimulator:
	$(XBUILD) archive ONLY_ACTIVE_ARCH=NO -project $(PROJECT) -scheme $(TARGET_TVOS) -destination "generic/platform=tvOS Simulator,name=Any tvOS Simulator Device" -archivePath $(BUILD_ROOT)/tvsimulator.xcarchive -sdk appletvsimulator SKIP_INSTALL=NO BUILD_LIBRARY_FOR_DISTRIBUTION=YES

tvosdevice:
	$(XBUILD) archive ONLY_ACTIVE_ARCH=NO -project $(PROJECT) -scheme $(TARGET_TVOS) -destination "generic/platform=tvOS,name=Any tvOS Device" -archivePath $(BUILD_ROOT)/tvos.xcarchive -sdk appletvos SKIP_INSTALL=NO BUILD_LIBRARY_FOR_DISTRIBUTION=YES

mac:
	$(XBUILD) archive ONLY_ACTIVE_ARCH=NO -project $(PROJECT) -scheme $(TARGET_MAC) -destination "generic/platform=macOS,name=Any Mac" -archivePath $(BUILD_ROOT)/mac.xcarchive SKIP_INSTALL=NO BUILD_LIBRARY_FOR_DISTRIBUTION=YES

xcframework:
	OVERWRITE="$(OVERWRITE)" "$(ROOT)/Scripts/build-xcframework.sh"

OVERWRITE ?= 0

dotnet:
	dotnet build "$(ROOT)/Drastic.SDWebImage.sln"

nuget:
	dotnet pack "$(ROOT)/Drastic.SDWebImage/Drastic.SDWebImage.csproj" --configuration Release

sharpie_ios:
	rm -rf $(BINDING_PROJECT_IOS)
	sharpie bind --sdk=$(IOS_SDK) --output="$(BINDING_PROJECT_IOS)" --namespace="Drastic.SDWebImage" --scope="$(FRAMEWORKS)/SDWebImage.xcframework/ios-arm64/SDWebImage.framework/Headers" $(FRAMEWORKS)/SDWebImage.xcframework/ios-arm64/SDWebImage.framework/Headers/*.h

sharpie_mac:
	rm -rf $(BINDING_PROJECT_MACOS)
	sharpie bind --sdk=$(MAC_SDK) --output="$(BINDING_PROJECT_MACOS)" --namespace="Drastic.SDWebImage" --scope="$(FRAMEWORKS)/SDWebImage.xcframework/macos-arm64_x86_64/SDWebImage.framework/Headers" $(FRAMEWORKS)/SDWebImage.xcframework/macos-arm64_x86_64/SDWebImage.framework/Headers/*.h