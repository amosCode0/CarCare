CarCare - Premium Digital Service Book
CarCare is a high-end, cross-platform mobile and web application built with Flutter and Firebase. It serves as a premium digital garage for vehicle owners, offering dynamic service tracking, predictive maintenance reminders, and a unique 3D vehicle visualization system.

Core Features
Smart 3D Visualization: Dynamically loads 3D vehicle models (.glb) from Firebase Storage based on user input, using a custom fuzzy search algorithm to match vehicle models gracefully.
Predictive Maintenance: Calculates estimated mileage based on daily average usage and triggers local push notifications for critical services (Oil change, Timing belt, EV/Hybrid battery check).
Digital Service Book: Allows users to log service tasks, track expenses, and export their full service history as a professionally formatted PDF.
Dual Display Garage: A clean, 3-slide carousel interface featuring the 3D model, a user-uploaded photo of their actual vehicle, and active service reminders.
Interactive Map: Integrated routing and map view for locating partner repair shops.
Multi-language & Theme Support: Includes English and Greek localization, along with Light and Dark mode variations.
Tech Stack
Framework: Flutter (Dart)
Backend & Database: Firebase (Firestore, Cloud Storage)
3D Rendering: model_viewer_plus (Google's web component)
PDF Generation: pdf & printing packages
Local Storage: shared_preferences
Maps: flutter_map & latlong2
Future Roadmap
Expansion of the generic 3D model database for a wider range of vehicle fallback options.
Integration of OBD2 Bluetooth scanning for real-time engine data.
B2B dashboard for partner repair shops to push service updates directly to customer devices.
