Task Manager (Flutter + Bloc + Realm + Dio)

A clean, offline-first Task Manager app built with Flutter, using Bloc for state management, Realm DB for local storage, and Dio for API communication.
The app supports local persistence, background sync, search, and CRUD operations.

✅ Add, update, delete tasks
🔄 Offline-first using Realm DB
🌐 Remote sync using Dio
⚡ Reactive UI with Bloc
🔍 Search tasks

1.)Clone the repo
git clone https://github.com/surbhi-s12/Task-manager.git
cd task_manager

2.)Install dependencies
flutter pub get

3.)Generate files
dart run build_runner build --delete-conflicting-outputs

4.)Run application
flutter run