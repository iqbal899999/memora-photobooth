import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/sample_data.dart';
import 'models/models.dart';
import 'screens/app_settings_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/empty_state_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/preview_edit_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/save_share_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/template_store_screen.dart';
import 'services/camera_helper.dart';
import 'services/firebase_auth_service.dart';
import 'services/user_storage_service.dart';
import 'theme/memora_theme.dart';
import 'widgets/photo_strip_widget.dart';
import 'widgets/quick_screen_switcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } catch (_) {}
  }
  try {
    await FirebaseAuthService.initializeFirebase();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  try {
    await UserStorageService.init();
  } catch (e) {
    debugPrint('UserStorage init error: $e');
  }
  runApp(const MemoraPhotoBoothApp());
}

class MemoraPhotoBoothApp extends StatelessWidget {
  const MemoraPhotoBoothApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memora Photo Booth',
      debugShowCheckedModeBanner: false,
      theme: MemoraTheme.themeData,
      home: const MemoraRootController(),
    );
  }
}

class MemoraRootController extends StatefulWidget {
  const MemoraRootController({super.key});

  @override
  State<MemoraRootController> createState() => _MemoraRootControllerState();
}

class _MemoraRootControllerState extends State<MemoraRootController> {
  // Screen Index:
  // 1: Splash Screen
  // 2: Onboarding Screen
  // 3: Home Screen
  // 4: Photo Booth (Camera)
  // 5: Preview & Edit
  // 6: Gallery
  // 7: Template Store
  // 8: Profile
  // 9: Save / Share
  // 10: Empty State
  // 11: Login Screen
  // 12: Register Screen
  int _currentScreen = 1;
  String? _prefillRegisterEmail;
  String? _prefillRegisterName;

  // Bottom Navigation Index (0: Home, 1: Gallery, 2: Profile)
  int _bottomNavIndex = 0;

  // App State
  late PhotoBoothTemplate _selectedTemplate;
  List<String> _currentPhotos = [];
  FilterPreset? _currentFilter;
  List<PlacedSticker> _currentStickers = [];
  String _currentCustomText = 'Small moments, big memories ♡';

  List<PhotoBoothItem> _galleryItems = [];

  UserProfile _userProfile = const UserProfile(
    name: 'Joko Widodo',
    username: '@jokowi',
    bio: 'Alumni Kehutanan UGM ✨ Bukti Ijazah Resmi ♡',
    avatarUrl: SampleData.jokowiPhotoUrl,
  );

  @override
  void initState() {
    super.initState();
    _selectedTemplate = SampleData.templates[0];
    _currentPhotos = List.from(SampleData.mockPortraits);
    _galleryItems = SampleData.getInitialGalleryItems();

    final account = UserStorageService.currentAccount;
    if (account != null) {
      // Sudah login di perangkat: langsung masuk ke Beranda tanpa menampilkan Splash
      _currentScreen = 3;
      _bottomNavIndex = 0;
      _userProfile = UserProfile(
        name: account.name,
        username: '@${account.username}',
        bio: account.bio,
        avatarUrl: account.avatarUrl,
      );
    }

    _loadUserSession();
  }

  Future<void> _loadUserSession() async {
    if (UserStorageService.currentAccount == null) {
      await UserStorageService.init();
    }
    final account = UserStorageService.currentAccount;
    if (account != null) {
      final items = await UserStorageService.loadUserGallery(account.username);
      if (mounted) {
        setState(() {
          _userProfile = UserProfile(
            name: account.name,
            username: '@${account.username}',
            bio: account.bio,
            avatarUrl: account.avatarUrl,
          );
          _galleryItems = items;
          if (_currentScreen == 1 || _currentScreen == 2 || _currentScreen == 11 || _currentScreen == 12) {
            _currentScreen = 3;
            _bottomNavIndex = 0;
          }
        });
      }
    }
  }

  void _onUserAuthenticated(UserAccount account) async {
    final items = await UserStorageService.loadUserGallery(account.username);
    if (!mounted) return;
    setState(() {
      _userProfile = UserProfile(
        name: account.name,
        username: '@${account.username}',
        bio: account.bio,
        avatarUrl: account.avatarUrl,
      );
      _galleryItems = items;
      _currentScreen = 3; // Navigate to Home
      _bottomNavIndex = 0;
    });
  }

  void _navigateToScreen(int screenNumber) {
    setState(() {
      _currentScreen = screenNumber;
      if (screenNumber == 3) _bottomNavIndex = 0;
      if (screenNumber == 6) _bottomNavIndex = 1;
      if (screenNumber == 8) _bottomNavIndex = 2;
    });
  }

  void _handleBottomNavTap(int index) {
    setState(() {
      _bottomNavIndex = index;
      if (index == 0) _currentScreen = 3; // Home
      if (index == 1) _currentScreen = 6; // Gallery
      if (index == 2) _currentScreen = 8; // Profile
    });
  }

  void _startPhotoBooth(PhotoBoothTemplate template) {
    setState(() {
      _selectedTemplate = template;
      _currentPhotos = [];
      _currentScreen = 4; // Camera
    });
  }

  Future<void> _uploadFromGalleryToBooth() async {
    final photos = await CameraHelper.pickMultipleImages();
    if (photos.isNotEmpty && mounted) {
      setState(() {
        _currentPhotos = photos;
        _currentScreen = 5; // Direct to Preview & Edit
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${photos.length} foto berhasil dimuat ke photo booth! 📸 ♡'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _onPhotosCaptured(List<String> photos) {
    setState(() {
      _currentPhotos = photos;
      _currentScreen = 5; // Preview & Edit
    });
  }

  void _onSaveFromEdit(
    PhotoBoothTemplate template,
    FilterPreset? filter,
    List<PlacedSticker> stickers,
    String? customText,
  ) {
    setState(() {
      _selectedTemplate = template;
      _currentFilter = filter;
      _currentStickers = stickers;
      _currentCustomText = customText ?? 'Small moments, big memories ♡';
      _currentScreen = 9; // Save / Share
    });
  }

  void _saveFinalToGallery() {
    setState(() {
      final newItem = PhotoBoothItem(
        id: 'booth_${DateTime.now().millisecondsSinceEpoch}',
        title: _currentCustomText.isNotEmpty ? _currentCustomText : 'Memora Session ♡',
        date: 'Today',
        photoUrls: _currentPhotos.isNotEmpty ? _currentPhotos : SampleData.mockPortraits,
        template: _selectedTemplate,
        isFavorite: true,
        likes: 1,
      );
      _galleryItems.insert(0, newItem);
    });

    // Persist gallery items specifically for this account (survives uninstall)
    final username = UserStorageService.currentAccount?.username ?? 'iqbal';
    UserStorageService.saveUserGallery(username, _galleryItems);
  }

  void _onUpdateProfile(UserProfile profile) {
    setState(() {
      _userProfile = profile;
    });
  }

  void _onToggleFavorite(PhotoBoothItem item) {
    setState(() {
      final idx = _galleryItems.indexWhere((it) => it.id == item.id);
      if (idx != -1) {
        final current = _galleryItems[idx];
        final nextFav = !current.isFavorite;
        _galleryItems[idx] = current.copyWith(
          isFavorite: nextFav,
          likes: nextFav ? current.likes + 1 : (current.likes > 0 ? current.likes - 1 : 0),
        );
      }
    });

    final username = UserStorageService.currentAccount?.username ?? 'iqbal';
    UserStorageService.saveUserGallery(username, _galleryItems);
  }

  void _onDeleteGalleryItem(PhotoBoothItem item) {
    setState(() {
      _galleryItems.removeWhere((it) => it.id == item.id);
    });

    final username = UserStorageService.currentAccount?.username ?? 'iqbal';
    UserStorageService.saveUserGallery(username, _galleryItems);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDECEF),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          decoration: BoxDecoration(
            color: MemoraTheme.softPinkBg,
            boxShadow: [
              BoxShadow(
                color: Colors.pink.shade100.withValues(alpha: 0.6),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.98, end: 1.0).animate(
                      CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                    ),
                    child: child,
                  ),
                );
              },
              child: KeyedSubtree(
                key: ValueKey<int>(_currentScreen),
                child: _buildActiveScreen(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveScreen() {
    switch (_currentScreen) {
      case 1:
        return SplashScreen(
          isLoggedIn: UserStorageService.currentAccount != null,
          loggedInUserName: UserStorageService.currentAccount?.name,
          onNext: () {
            if (UserStorageService.currentAccount != null) {
              _navigateToScreen(3); // Already logged in, go to Home
            } else {
              _navigateToScreen(2); // Go to Onboarding
            }
          },
        );

      case 2:
        return OnboardingScreen(
          onNext: () => _navigateToScreen(11), // Go to Login
          onBack: () => _navigateToScreen(1),
        );

      case 3:
        return HomeScreen(
          userName: _userProfile.name,
          onNewPhotoBooth: () => _startPhotoBooth(_selectedTemplate),
          onOpenGallery: () => _navigateToScreen(6),
          onOpenTemplates: () => _navigateToScreen(7),
          onOpenStickers: () => _navigateToScreen(5),
          onOpenSettings: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (ctx) => AppSettingsScreen(
                  onReplayOnboarding: () => _navigateToScreen(2),
                ),
              ),
            );
          },
          onSelectTemplate: (tpl) => _startPhotoBooth(tpl),
          onUploadFromGallery: _uploadFromGalleryToBooth,
          currentNavIndex: _bottomNavIndex,
          onNavTap: _handleBottomNavTap,
          onOpenSwitcher: () => QuickScreenSwitcher.show(context, _navigateToScreen),
        );

      case 4:
        return CameraScreen(
          template: _selectedTemplate,
          onPhotosCaptured: _onPhotosCaptured,
          onClose: () => _navigateToScreen(3),
          onOpenGallery: () => _navigateToScreen(6),
        );

      case 5:
        return PreviewEditScreen(
          capturedPhotos: _currentPhotos,
          initialTemplate: _selectedTemplate,
          onSave: _onSaveFromEdit,
          onClose: () => _navigateToScreen(3),
        );

      case 6:
        return GalleryScreen(
          galleryItems: _galleryItems,
          onBack: () => _navigateToScreen(3),
          onGoToBooth: () => _startPhotoBooth(_selectedTemplate),
          onSelectItem: (item) {
            setState(() {
              _selectedTemplate = item.template;
              _currentPhotos = item.photoUrls;
              _currentScreen = 9; // Save / Share
            });
          },
          onToggleFavorite: _onToggleFavorite,
          onDeleteItem: _onDeleteGalleryItem,
          currentNavIndex: _bottomNavIndex,
          onNavTap: _handleBottomNavTap,
          onToggleEmptyState: () => _navigateToScreen(10),
        );

      case 7:
        return TemplateStoreScreen(
          onBack: () => _navigateToScreen(3),
          onSelectTemplate: (tpl) => _startPhotoBooth(tpl),
        );

      case 8:
        return ProfileScreen(
          profile: _userProfile,
          currentNavIndex: _bottomNavIndex,
          onNavTap: _handleBottomNavTap,
          onOpenMyPhotos: () => _navigateToScreen(6),
          onOpenMyTemplates: () => _navigateToScreen(7),
          onUpdateProfile: _onUpdateProfile,
          onReplayOnboarding: () => _navigateToScreen(2),
          onLogout: () async {
            await FirebaseAuthService.signOut();
            _navigateToScreen(11); // Go to login
          },
          totalPhotos: _galleryItems.length,
          totalFavorites: _galleryItems.where((it) => it.isFavorite).length,
          totalCollections: _galleryItems.isEmpty ? 0 : 1,
        );

      case 9:
        return SaveShareScreen(
          template: _selectedTemplate,
          photos: _currentPhotos.isNotEmpty ? _currentPhotos : SampleData.mockPortraits,
          filter: _currentFilter,
          stickers: _currentStickers,
          customText: _currentCustomText,
          onBack: () => _navigateToScreen(5),
          onHome: () => _navigateToScreen(3),
          onSaveToGallery: _saveFinalToGallery,
          onOpenGallery: () => _navigateToScreen(6),
        );

      case 10:
        return EmptyStateScreen(
          onBack: () => _navigateToScreen(6),
          onHome: () => _navigateToScreen(3),
          onGoToPhotoBooth: () => _startPhotoBooth(_selectedTemplate),
        );

      case 11:
        return LoginScreen(
          onLoginSuccess: () {
            if (UserStorageService.currentAccount != null) {
              _onUserAuthenticated(UserStorageService.currentAccount!);
            } else {
              _navigateToScreen(3);
            }
          },
          onGoToRegister: ([email, name]) {
            setState(() {
              _prefillRegisterEmail = email;
              _prefillRegisterName = name;
            });
            _navigateToScreen(12);
          },
        );

      case 12:
        return RegisterScreen(
          initialEmail: _prefillRegisterEmail,
          initialName: _prefillRegisterName,
          onRegisterSuccess: () {
            if (UserStorageService.currentAccount != null) {
              _onUserAuthenticated(UserStorageService.currentAccount!);
            } else {
              _navigateToScreen(3);
            }
          },
          onGoToLogin: () => _navigateToScreen(11),
        );

      default:
        return HomeScreen(
          userName: _userProfile.name,
          onNewPhotoBooth: () => _startPhotoBooth(_selectedTemplate),
          onOpenGallery: () => _navigateToScreen(6),
          onOpenTemplates: () => _navigateToScreen(7),
          onOpenStickers: () => _navigateToScreen(5),
          onOpenSettings: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (ctx) => AppSettingsScreen(
                  onReplayOnboarding: () => _navigateToScreen(2),
                ),
              ),
            );
          },
          onSelectTemplate: (tpl) => _startPhotoBooth(tpl),
          onUploadFromGallery: _uploadFromGalleryToBooth,
          currentNavIndex: _bottomNavIndex,
          onNavTap: _handleBottomNavTap,
        );
    }
  }
}
