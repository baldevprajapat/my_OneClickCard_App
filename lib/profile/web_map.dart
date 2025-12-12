import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class AdvancedMapPicker extends StatefulWidget {
  const AdvancedMapPicker({super.key});

  @override
  State<AdvancedMapPicker> createState() => _AdvancedMapPickerState();
}

class _AdvancedMapPickerState extends State<AdvancedMapPicker> {
  late final WebViewController _controller;
  final TextEditingController _searchController = TextEditingController();

  // 🔴 NEW: Address edit karne ke liye Controller
  final TextEditingController _addressEditController = TextEditingController();

  Timer? _debounce;
  bool _isFetchingAddress = false;
  List<dynamic> _searchResults = [];
  bool _isSearching = false;
  Map<String, dynamic>? currentCenter;

  // HTML Map (OpenStreetMap)
  final String _mapHtml = '''
    <!DOCTYPE html>
    <html>
    <head>
      <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
      <link rel="stylesheet" href="https://unpkg.com/leaflet@1.7.1/dist/leaflet.css" />
      <style>
        body { margin: 0; padding: 0; }
        #map { width: 100%; height: 100vh; }
        .leaflet-control-attribution { display: none; }
      </style>
    </head>
    <body>
      <div id="map"></div>
      <script src="https://unpkg.com/leaflet@1.7.1/dist/leaflet.js"></script>
      <script>
        var map = L.map('map', {zoomControl: false}).setView([20.5937, 78.9629], 5);
        
        L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
          maxZoom: 19,
          attribution: '© OpenStreetMap'
        }).addTo(map);

        function sendCenter() {
          var center = map.getCenter();
          LocationChannel.postMessage(JSON.stringify({
            'lat': center.lat,
            'lng': center.lng,
            'type': 'moveEnd'
          }));
        }

        map.on('moveend', function() {
           sendCenter();
        });

        function moveToLocation(lat, lng) {
          map.setView([lat, lng], 18);
        }
      </script>
    </body>
    </html>
  ''';

  // --- Logic 1: Search Suggestions ---
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.length > 2) {
        _fetchSearchResults(query);
      } else {
        setState(() => _searchResults = []);
      }
    });
  }

  Future<void> _fetchSearchResults(String query) async {
    setState(() => _isSearching = true);
    final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=$query&format=json&addressdetails=1&limit=5');
    try {
      final response = await http.get(url, headers: {'User-Agent': 'visiting_card_app'});
      if (response.statusCode == 200) {
        setState(() => _searchResults = json.decode(response.body));
      }
    } catch (e) {
      debugPrint("Search Error: $e");
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _selectSearchResult(dynamic result) {
    FocusScope.of(context).unfocus();
    setState(() {
      _searchResults = [];
      _searchController.text = result['display_name'];

      // Search select karte hi niche wala box bhi update kar do
      _addressEditController.text = result['display_name'];
    });

    double lat = double.parse(result['lat']);
    double lon = double.parse(result['lon']);
    _controller.runJavaScript('moveToLocation($lat, $lon)');
    // Address fetch ki zaroorat nahi kyunki humne already set kar diya
  }

  // --- Logic 2: Reverse Geocoding (Auto Address Fill) ---
  Future<void> _getAddressFromLatLng(double lat, double lng) async {
    // Agar user khud type kar raha hai, to auto-update mat karo (Optional logic)
    // Lekin map drag par usually address update hona chahiye

    setState(() {
      _isFetchingAddress = true;
      _addressEditController.text = "Fetching address..."; // Loading text inside box
    });

    final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lng&format=json');

    try {
      final response = await http.get(url, headers: {'User-Agent': 'visiting_card_app'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            // 🔴 Auto-fill the editable box
            _addressEditController.text = data['display_name'] ?? "";
          });
        }
      }
    } catch (e) {
      debugPrint("Address Error: $e");
    } finally {
      if (mounted) setState(() => _isFetchingAddress = false);
    }
  }

  // --- Logic 3: Current Location ---
  Future<void> _goToCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enable GPS')));
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    setState(() => _isFetchingAddress = true);
    final position = await Geolocator.getCurrentPosition();
    _controller.runJavaScript('moveToLocation(${position.latitude}, ${position.longitude})');
    await _getAddressFromLatLng(position.latitude, position.longitude);
  }

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..addJavaScriptChannel(
        'LocationChannel',
        onMessageReceived: (JavaScriptMessage message) {
          final data = jsonDecode(message.message);
          currentCenter = data;
          if (data['type'] == 'moveEnd') {
            double lat = double.parse(data['lat'].toString());
            double lng = double.parse(data['lng'].toString());
            _getAddressFromLatLng(lat, lng);
          }
        },
      )
      ..loadHtmlString(_mapHtml);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, // Keyboard aane par screen upar ho jaye
      body: Stack(
        children: [
          // LAYER 1: Map
          Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? 0 : 0),
            child: WebViewWidget(controller: _controller),
          ),

          // LAYER 2: Pin
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 40.0),
              child: Icon(Icons.location_on_sharp, size: 45, color: Colors.red),
            ),
          ),

          // LAYER 3: Search Bar
          Positioned(
            top: 50,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search city or area...',
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      suffixIcon: _isSearching
                          ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.search, color: Colors.blue),
                    ),
                  ),
                ),
                if (_searchResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    constraints: const BoxConstraints(maxHeight: 200),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                    ),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: _searchResults.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _searchResults[index];
                        return ListTile(
                          title: Text(item['display_name'].toString().split(',')[0], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(item['display_name'], maxLines: 1, overflow: TextOverflow.ellipsis),
                          onTap: () => _selectSearchResult(item),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // LAYER 4: Bottom Sheet with Manual Edit
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, -2))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Confirm Shop Location:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 10),

                  // 🔴 Editable Text Field for Custom Address
                  TextField(
                    controller: _addressEditController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: "Enter Shop No., Street, Area...",
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      prefixIcon: _isFetchingAddress
                          ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.edit_location_alt, color: Colors.orange),
                    ),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (currentCenter != null) {
                          // Return Lat, Lng AND Manual Address
                          Navigator.pop(context, {
                            'lat': currentCenter!['lat'],
                            'lng': currentCenter!['lng'],
                            'address': _addressEditController.text // User ka likha hua address
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please wait for map to load')));
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFDB1D),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Confirm Location', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // GPS Button
          Positioned(
            bottom: 230, // Thoda aur upar kiya kyunki niche wala box bada ho gaya hai
            right: 16,
            child: FloatingActionButton(
              backgroundColor: Colors.white,
              onPressed: _goToCurrentLocation,
              child: const Icon(Icons.gps_fixed, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }
}