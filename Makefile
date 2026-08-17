.PHONY: build app run clean

build:
	xcodebuild -project localhostnt.xcodeproj -scheme localhostnt -configuration Debug build

app:
	./scripts/build-app.sh

run: app
	open "dist/localhost'nt.app"

clean:
	xcodebuild -project localhostnt.xcodeproj -scheme localhostnt clean
	rm -rf "dist/localhost'nt.app"
