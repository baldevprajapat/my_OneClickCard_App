import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For HapticFeedback
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lottie/lottie.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:uuid/uuid.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart';
import 'package:visiting_card/services/api_service.dart';

// --- CONFIGURATION ---
// ⚠️ IMPORTANT: Ensure this Key has 'Places API' & 'Maps SDK' enabled.
const String kGoogleApiKey = "AIzaSyDyjKh35HS1TzDWgmDKCe-NZh2GVF9Y1UY";

// --- MODEL ---
class CardItem {
  final int id;
  final String title;
  final String lottiePath;

  CardItem({required this.id, required this.title, required this.lottiePath});

  factory CardItem.fromJson(Map<String, dynamic> json) {
    return CardItem(
      id: int.parse(json['id'].toString()),
      title: json['business_name'] ?? 'Untitled Card',
      lottiePath: 'assets/icons/Talent Search.json',
    );
  }
}

class AdvancedMapPicker extends StatefulWidget {
  final int? initialCardId;
  final int userId;

  const AdvancedMapPicker({
    super.key,
    this.initialCardId,
    required this.userId,
  });

  @override
  State<AdvancedMapPicker> createState() => _AdvancedMapPickerState();
}

class _AdvancedMapPickerState extends State<AdvancedMapPicker>
    with TickerProviderStateMixin {
  // --- CONTROLLERS ---
  final Completer<GoogleMapController> _mapController = Completer();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();

  // Voice & Animation
  late stt.SpeechToText _speech;
  bool _isListening = false;
  late AnimationController _pinAnimationController;
  late Animation<double> _pinAnimation;

  // --- STATE VARIABLES ---
  List<CardItem> _cards = [];
  CardItem? _selectedCard;
  bool _isDropdownOpen = false;

  // Loading States
  bool _isLoadingCards = true;
  bool _isFetchingAddress = false;
  bool _isSearching = false;
  bool _isSearchFocused = false;

  // Google Places Data
  List<dynamic> _placePredictions = [];
  Timer? _debounce;
  Timer? _mapIdleDebounce;
  String? _sessionToken;
  var uuid = const Uuid();

  // Logic Flags
  bool _showCoordinates = false;
  bool _ignoreNextCameraMove = false;
  bool _isMapMoving = false;
  bool _programmaticTextChange =
      false; // Prevents API call when selecting a result
  String _currentDetectedLocationName = "Locating...";

  // Default Location (India Center)
  static const CameraPosition _kDefaultLocation = CameraPosition(
    target: LatLng(20.5937, 78.9629),
    zoom: 5,
  );

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _searchController.addListener(_onSearchChanged);
    _initPinAnimation();
    _fetchUserCards();
    _determinePosition();
  }

  void _initPinAnimation() {
    _pinAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _pinAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _pinAnimationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _addressController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _pinAnimationController.dispose();
    _debounce?.cancel();
    _mapIdleDebounce?.cancel();
    super.dispose();
  }

  // --- 1. VOICE COMMAND ---
  Future<void> _listenToVoice() async {
    var status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Microphone permission required')));
      return;
    }

    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) {
          if (val == 'notListening' && mounted) {
            setState(() => _isListening = false);
          }
        },
        onError: (val) {
          if (mounted) setState(() => _isListening = false);
        },
      );

      if (available) {
        setState(() => _isListening = true);
        HapticFeedback.heavyImpact();

        _speech.listen(
          onResult: (val) {
            setState(() {
              _searchController.text = val.recognizedWords;
              if (val.recognizedWords.length > 2) {
                _programmaticTextChange = false; // Ensure search triggers
                _fetchGooglePlaces(val.recognizedWords);
              }
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  // --- 2. GOOGLE PLACES API (Optimized for Instant Search) ---
  void _onSearchChanged() {
    // If text was changed programmatically (by selecting a result), don't search
    if (_programmaticTextChange) {
      _programmaticTextChange = false;
      return;
    }

    if (_sessionToken == null) {
      setState(() => _sessionToken = uuid.v4());
    }

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // Reduced debounce to 300ms for "Instant" feel
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (_searchController.text.length > 2) {
        _fetchGooglePlaces(_searchController.text);
      } else {
        setState(() => _placePredictions = []);
      }
    });
  }

  Future<void> _fetchGooglePlaces(String input) async {
    if (input.isEmpty) return;
    setState(() => _isSearching = true);

    // ✅ ADDED: components=country:in (Restricts to India for better accuracy)
    final String url =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=$kGoogleApiKey&sessiontoken=$_sessionToken&components=country:in';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          setState(() => _placePredictions = data['predictions']);
        } else {
          // If ZERO_RESULTS or other status, clear list
          setState(() => _placePredictions = []);
        }
      }
    } catch (e) {
      debugPrint("Network/API Error: $e");
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  // --- 3. GET PLACE DETAILS ---
  Future<void> _selectPlaceResult(String placeId, String description) async {
    FocusScope.of(context).unfocus();

    setState(() {
      _isSearchFocused = false;
      _programmaticTextChange = true; // Prevent search trigger
      _searchController.text = description;
      _placePredictions = [];
    });

    _sessionToken = null; // Reset session for billing optimization

    final String url =
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=geometry&key=$kGoogleApiKey';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final location = data['result']['geometry']['location'];
          final lat = location['lat'];
          final lng = location['lng'];

          // Move map and fetch address
          _updateUIWithLocation(LatLng(lat, lng),
              fetchAddress: true, moveMap: true);
        }
      }
    } catch (e) {
      debugPrint("Place Details Error: $e");
    }
  }

  // --- 4. DATA & LOCATION LOGIC ---
  Future<void> _fetchUserCards() async {
    try {
      final response = await ApiService.fetchUserCards();
      if (mounted) {
        setState(() {
          _isLoadingCards = false;
          if (response['status'] == true && response['data'] != null) {
            List<dynamic> data = response['data'];
            _cards = data.map((json) => CardItem.fromJson(json)).toList();

            if (_cards.isNotEmpty) {
              _selectedCard = widget.initialCardId != null
                  ? _cards.firstWhere((c) => c.id == widget.initialCardId,
                      orElse: () => _cards.first)
                  : _cards.first;
              _fetchSavedLocation(_selectedCard!.id);
            }
          }
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingCards = false);
    }
  }

  Future<void> _fetchSavedLocation(int cardId) async {
    try {
      final response =
          await ApiService().getCardLocation(widget.userId, cardId);
      if (response['status'] == true && response['data'] != null) {
        var data = response['data'];
        double lat = double.tryParse(data['latitude'].toString()) ?? 0.0;
        double lng = double.tryParse(data['longitude'].toString()) ?? 0.0;
        if (lat != 0.0 && lng != 0.0) {
          _updateUIWithLocation(LatLng(lat, lng),
              fetchAddress: true, moveMap: true);
        }
      }
    } catch (e) {
      debugPrint("Error fetching saved location: $e");
    }
  }

  Future<void> _updateUIWithLocation(LatLng target,
      {bool fetchAddress = true, bool moveMap = false}) async {
    if (moveMap) {
      final GoogleMapController controller = await _mapController.future;
      _ignoreNextCameraMove = true;
      controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(
            target: target, zoom: 17), // Zoom 17 is standard for buildings
      ));
    }

    if (mounted) {
      _latController.text = target.latitude.toStringAsFixed(6);
      _lngController.text = target.longitude.toStringAsFixed(6);
    }

    if (fetchAddress) {
      _getAddressFromLatLng(target);
    }
  }

  Future<void> _getAddressFromLatLng(LatLng pos) async {
    if (!mounted) return;
    setState(() => _isFetchingAddress = true);

    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(pos.latitude, pos.longitude);

      if (placemarks.isNotEmpty && mounted) {
        Placemark place = placemarks[0];

        // Industry Standard Name Logic
        String name = place.name ?? "";
        String subLocality = place.subLocality ?? "";
        String locality = place.locality ?? "";

        // Decide the "Bold" Title (Zomato Style)
        // If the name is just a street number, prefer the subLocality
        String displayTitle = (name == place.street) ? subLocality : name;
        if (displayTitle.isEmpty) displayTitle = subLocality;
        if (displayTitle.isEmpty) displayTitle = locality;
        if (displayTitle.isEmpty) displayTitle = "Selected Location";

        // Construct Full Address
        String fullAddr = [
          place.street,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.postalCode
        ].where((e) => e != null && e.isNotEmpty).join(', ');

        setState(() {
          _addressController.text = fullAddr;
          _currentDetectedLocationName = displayTitle;
          _isFetchingAddress = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isFetchingAddress = false);
    }
  }

  Future<void> _determinePosition() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _isSearchFocused = false;
      _searchController.clear();
      _placePredictions = [];
    });

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enable Location Services')));
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Location permissions are permanently denied')));
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    _updateUIWithLocation(LatLng(position.latitude, position.longitude),
        fetchAddress: true, moveMap: true);
  }

  void _onManualCoordinatesSubmitted() {
    FocusScope.of(context).unfocus();
    double? lat = double.tryParse(_latController.text);
    double? lng = double.tryParse(_lngController.text);
    if (lat != null && lng != null) {
      _updateUIWithLocation(LatLng(lat, lng),
          fetchAddress: true, moveMap: true);
    }
  }

  void _onCameraMoveStarted() {
    if (_mapIdleDebounce?.isActive ?? false) _mapIdleDebounce!.cancel();
    setState(() => _isMapMoving = true);
    _pinAnimationController.forward();
  }

  void _onCameraIdle() async {
    setState(() => _isMapMoving = false);
    _pinAnimationController.reverse();

    if (_ignoreNextCameraMove) {
      _ignoreNextCameraMove = false;
      return;
    }

    // Debounce the reverse geocoding to avoid API spam when scrolling fast
    _mapIdleDebounce = Timer(const Duration(milliseconds: 500), () async {
      final GoogleMapController controller = await _mapController.future;
      LatLngBounds bounds = await controller.getVisibleRegion();
      LatLng center = LatLng(
        (bounds.northeast.latitude + bounds.southwest.latitude) / 2,
        (bounds.northeast.longitude + bounds.southwest.longitude) / 2,
      );
      _updateUIWithLocation(center, fetchAddress: true, moveMap: false);
    });
  }

  // --- WIDGETS ---
  Widget _buildSearchResultRow(String title, String subtitle, IconData icon,
      Color iconColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade200)),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.black87)),
                  if (subtitle.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(subtitle,
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardDropdown() {
    if (_cards.isEmpty) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () => setState(() => _isDropdownOpen = !_isDropdownOpen),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 24,
              width: 24,
              child: _selectedCard != null
                  ? Lottie.asset(
                      _selectedCard!.lottiePath,
                      repeat: true,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.credit_card, size: 20),
                    )
                  : const Icon(Icons.credit_card, size: 20),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                _selectedCard?.title ?? 'Select Card',
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    final bool showBottomSheet = !_isSearchFocused && _placePredictions.isEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // 1. MAP LAYER
          Positioned.fill(
            bottom: showBottomSheet ? 250 : 0, // Adjust map height dynamically
            child: GoogleMap(
              mapType: MapType.normal,
              initialCameraPosition: _kDefaultLocation,
              onMapCreated: (c) => _mapController.complete(c),
              onCameraMoveStarted: _onCameraMoveStarted,
              onCameraIdle: _onCameraIdle,
              zoomControlsEnabled: false,
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              padding: const EdgeInsets.only(top: 110), // Logo padding
            ),
          ),

          // 2. PIN LAYER
          Positioned(
            top: 0,
            bottom: showBottomSheet ? 250 : 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: AnimatedBuilder(
                  animation: _pinAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, -_pinAnimation.value - 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Tooltip helper
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(12)),
                            child: const Text("Move map",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 2),
                          const Icon(Icons.location_on,
                              size: 48, color: Color(0xFFE23744)),
                          // Shadow
                          Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                  color: Colors.black26,
                                  shape: BoxShape.circle))
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // 3. TOP SEARCH & DROPDOWN
          Positioned(
            top: -8,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SEARCH BAR
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            color: Colors.white70,
                            //borderRadius: BorderRadius.circular(12),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4))
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                                color: Colors.black87, size: 20),
                            tooltip: "Go Back",
                            onPressed: () {
                              // Agar user search kar raha tha, toh pehle search overlay band karo
                              if (_isSearchFocused ||
                                  _placePredictions.isNotEmpty ||
                                  _searchController.text.isNotEmpty) {
                                setState(() {
                                  _searchController.clear();
                                  _isSearchFocused = false;
                                  _placePredictions = [];
                                  FocusScope.of(context).unfocus();
                                });
                              } else {
                                // Agar search band hai, toh normally pichli screen par jao
                                Navigator.pop(context);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4))
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: _searchController,
                                  onTap: () =>
                                      setState(() => _isSearchFocused = true),
                                  decoration: InputDecoration(
                                    hintText: 'Search Your "Destination"',
                                    hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14),
                                    prefixIcon: const Icon(Icons.search,
                                        color: Color(0xFFE23744)),
                                    suffixIcon: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        GestureDetector(
                                          onTap: _listenToVoice,
                                          child: Padding(
                                            padding: const EdgeInsets.all(10),
                                            child: Icon(
                                              _isListening
                                                  ? Icons.mic
                                                  : Icons.mic_none,
                                              color: _isListening
                                                  ? Colors.red
                                                  : Colors.grey,
                                              size: 22,
                                            ),
                                          ),
                                        ),
                                        if (_searchController.text.isNotEmpty ||
                                            _isSearchFocused)
                                          IconButton(
                                            icon: const Icon(Icons.close,
                                                color: Colors.grey, size: 20),
                                            onPressed: () {
                                              setState(() {
                                                _searchController.clear();
                                                _isSearchFocused = false;
                                                _placePredictions = [];
                                                FocusScope.of(context)
                                                    .unfocus();
                                              });
                                            },
                                          ),
                                      ],
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 14),
                                  ),
                                ),

                                // SEARCH RESULTS LIST (Expandable Overlay)
                                if (_isSearchFocused ||
                                    _placePredictions.isNotEmpty)
                                  Container(
                                    constraints: BoxConstraints(
                                        maxHeight:
                                            MediaQuery.of(context).size.height *
                                                0.5),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.only(
                                          bottomLeft: Radius.circular(12),
                                          bottomRight: Radius.circular(12)),
                                    ),
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Divider(height: 1),

                                          _buildSearchResultRow(
                                              "Current Location",
                                              "Using GPS",
                                              Icons.my_location,
                                              Colors.blue.shade700,
                                              _determinePosition),

                                          if (_placePredictions.isEmpty &&
                                              _searchController.text.isEmpty)
                                            const Padding(
                                              padding: EdgeInsets.all(16.0),
                                              child: Text("RECENT LOCATIONS",
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      letterSpacing: 1.2,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.grey)),
                                            ),

                                          // Google Place Predictions
                                          ..._placePredictions.map((item) {
                                            final structuredFormatting =
                                                item['structured_formatting'] ??
                                                    {};
                                            final mainText =
                                                structuredFormatting[
                                                        'main_text'] ??
                                                    item['description'];
                                            final secondaryText =
                                                structuredFormatting[
                                                        'secondary_text'] ??
                                                    '';

                                            return ListTile(
                                              leading: Container(
                                                padding:
                                                    const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                    color: Colors.grey.shade100,
                                                    shape: BoxShape.circle),
                                                child: const Icon(
                                                    Icons.location_on,
                                                    color: Colors.black54,
                                                    size: 20),
                                              ),
                                              title: Text(mainText,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 14)),
                                              subtitle: secondaryText.isNotEmpty
                                                  ? Text(secondaryText,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.grey))
                                                  : null,
                                              onTap: () => _selectPlaceResult(
                                                  item['place_id'],
                                                  item['description']),
                                            );
                                          }),

                                          if (_isSearching)
                                            const Padding(
                                                padding: EdgeInsets.all(20),
                                                child: Center(
                                                    child:
                                                        CircularProgressIndicator())),

                                          // Footer
                                          if (_placePredictions.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: Center(
                                                child: Text("powered by Google",
                                                    style: TextStyle(
                                                        color: Colors
                                                            .grey.shade300,
                                                        fontSize: 10)),
                                              ),
                                            )
                                        ],
                                      ),
                                    ),
                                  )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // DROPDOWN (Only visible when not searching)
                  if (!_isSearchFocused && _placePredictions.isEmpty)
                    Padding(
                      padding:
                          const EdgeInsets.only(left: 16, right: 16, top: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCardDropdown(),
                          if (_isDropdownOpen)
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black12, blurRadius: 10)
                                ],
                              ),
                              child: Column(
                                children: _cards
                                    .map((card) => ListTile(
                                          dense: true,
                                          title: Text(card.title,
                                              style: const TextStyle(
                                                  fontSize: 13)),
                                          leading: const Icon(Icons.credit_card,
                                              size: 20, color: Colors.black54),
                                          onTap: () {
                                            setState(() {
                                              _selectedCard = card;
                                              _isDropdownOpen = false;
                                            });
                                            _fetchSavedLocation(card.id);
                                          },
                                        ))
                                    .toList(),
                              ),
                            )
                        ],
                      ),
                    )
                ],
              ),
            ),
          ),

          // 4. BOTTOM SHEET (Address Confirmation)
          if (showBottomSheet)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                    20, 20, 20, 16 + MediaQuery.of(context).padding.bottom),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 20,
                        offset: Offset(0, -5))
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                        child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(2)))),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: Color(0xFFE23744), size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text("Confirm Location",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade800)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Address Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _currentDetectedLocationName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.black87),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _addressController,
                            maxLines: 2,
                            minLines: 1,
                            style: TextStyle(
                                color: Colors.grey.shade700, fontSize: 13),
                            decoration: const InputDecoration.collapsed(
                                hintText: "Fetching precise address..."),
                          ),
                          if (_isFetchingAddress)
                            const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: LinearProgressIndicator(minHeight: 2)),
                        ],
                      ),
                    ),

                    // Coordinates Toggle
                    GestureDetector(
                      onTap: () =>
                          setState(() => _showCoordinates = !_showCoordinates),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          _showCoordinates
                              ? "Hide Coordinates"
                              : "Edit Coordinates",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.blue.shade700,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),

                    if (_showCoordinates)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                                child: _buildCoordField(_latController, "Lat")),
                            const SizedBox(width: 10),
                            Expanded(
                                child: _buildCoordField(_lngController, "Lng")),
                            IconButton(
                                onPressed: _onManualCoordinatesSubmitted,
                                icon: const Icon(Icons.check_circle,
                                    color: Colors.green))
                          ],
                        ),
                      ),

                    // Main Button
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isFetchingAddress
                            ? null
                            : () {
                                if (_selectedCard == null) {
                                  AppSnackBar.show(
                                    context,
                                    message: "Please select a card first",
                                    type: ContentType.warning,
                                  );
                                  return;
                                }
                                Navigator.pop(context, {
                                  'lat': double.tryParse(_latController.text) ??
                                      0.0,
                                  'lng': double.tryParse(_lngController.text) ??
                                      0.0,
                                  'address': _addressController.text,
                                  'card_id': _selectedCard!.id
                                });
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFDB1D),
                          foregroundColor: Colors.black87,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                          shadowColor: Colors.black45,
                        ),
                        child: Text(
                            _isFetchingAddress
                                ? "Locating..."
                                : "Confirm Location",
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            )
        ],
      ),
    );
  }

  Widget _buildCoordField(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300)),
      ),
    );
  }
}
