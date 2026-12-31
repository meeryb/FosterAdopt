# FosterAdopt

A mobile app that brings together, in one place, every animal in Morocco that needs help: animals to adopt, animals in urgent need of rescue, and lost or found pets.

## Why this app

In Morocco there is no dedicated app for this. Today, people post in Facebook groups. Those posts get buried within hours, the right person rarely sees them, and many people don't even bother posting because they assume the owner or a real adopter will never find it. As a result, lost pets are not found, urgent cases are not seen in time, and adoptable animals wait much longer than they should.

FosterAdopt replaces scattered posts with one searchable place, organized by category, city and animal type, so each announcement reaches the people who can actually help.

## Features

### Three types of announcements
- **Adoption**: animals looking for a new home. The poster gives the sex and the health details (vaccinated, dewormed, neutered).
- **Urgency**: animals that need rescue or immediate help, such as injured or abandoned animals.
- **Lost & Found**: pets that are lost, or animals that someone found. Each post is marked **Lost** or **Found**.

### Posting an announcement
- Choose the category, then fill in a short form: title, description, animal type (cat or dog), city and phone number.
- Add several photos.
- Required fields are checked before publishing.
- Edit or delete your announcements at any time from **My Animals**.

### Browsing and filters
- One tab per category.
- Filter by **city** and **animal type**.
- For adoption, also filter by **vaccinated**, **dewormed** and **neutered**.
- Detail page with a photo gallery (zoomable), all the information and the poster's contact.

### Contact and sharing
- Call the poster directly from the announcement.
- Share an announcement outside the app (WhatsApp, Messenger and so on) to reach more people.

### Account
- Sign up and log in.
- Profile page and profile editing.
- **Favorites** to save announcements.
- Help center.
- Account deletion.

### Languages
- French, English and Arabic.

## Tech stack
- **Flutter** (Dart), for Android and iOS
- **Firebase Authentication** for accounts
- **Cloud Firestore** for announcements and users
- **Cloudinary / Firebase Storage** for photos
- `url_launcher`, `share_plus`, `photo_view`, `cached_network_image`, `image_picker`

## Getting started

1. Install Flutter: https://docs.flutter.dev/get-started/install
2. Clone the repo:
   ```
   git clone https://github.com/meeryb/FosterAdopt.git
   cd FosterAdopt
   flutter pub get
   ```
3. Firebase config files are **not** in the repo, for security. Create your own Firebase project and add:
   - `lib/firebase_options.dart` (generated with `flutterfire configure`)
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
4. Run the app:
   ```
   flutter run
   ```

## Project status
The first version works: posting, browsing, filtering, favorites, accounts and the three languages.

## Roadmap
- Map view of announcements by location
- Notifications when a new announcement matches a saved search (for example, lost cats in Rabat)
- Matching between "Lost" and "Found" posts for the same city and animal type
- Moderation and reporting of fake or duplicate posts
- Profiles for shelters and rescue associations
- More animal types besides cats and dogs

## License
MIT
