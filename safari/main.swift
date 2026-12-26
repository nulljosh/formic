// Host app for the Safari extension. Safari only loads web extensions that
// ship inside an app, so this just opens Safari's Extensions settings and quits.
import SafariServices

let extensionID = "com.nulljosh.youtube-punisher.extension"

SFSafariApplication.showPreferencesForExtension(withIdentifier: extensionID) { error in
    if let error = error {
        FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
        exit(1)
    }
    exit(0)
}
dispatchMain()
