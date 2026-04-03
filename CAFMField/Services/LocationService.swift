////
////import Foundation
////import CoreLocation
////import Combine
////class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
////    static let shared = LocationService()
////    private let manager = CLLocationManager()
////
////    @Published var currentLocation: CLLocationCoordinate2D?
////    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
////
////    override init() {
////        super.init()
////        manager.delegate = self
////        manager.desiredAccuracy = kCLLocationAccuracyBest
////        manager.requestWhenInUseAuthorization()
////    }
////
////    func requestLocation() {
////        manager.requestLocation()
////    }
////
////    func startUpdating() {
////        manager.startUpdatingLocation()
////    }
////
////    func stopUpdating() {
////        manager.stopUpdatingLocation()
////    }
////
////    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
////        currentLocation = locations.last?.coordinate
////    }
////
////    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
////        authorizationStatus = status
////        if status == .authorizedWhenInUse || status == .authorizedAlways {
////            manager.requestLocation()
////        }
////    }
////
////    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
////        print("Location error: \(error.localizedDescription)")
////    }
////
////    // MARK: - Point-in-Polygon Geofence Check
////    static func isPointInsidePolygon(point: CLLocationCoordinate2D, polygon: [CLLocationCoordinate2D]) -> Bool {
////        let n = polygon.count
////        guard n >= 3 else { return false }
////        var inside = false
////        var j = n - 1
////        for i in 0..<n {
////            let pi = polygon[i]
////            let pj = polygon[j]
////            if (pi.longitude > point.longitude) != (pj.longitude > point.longitude) {
////                let intersectLat = (pj.latitude - pi.latitude)
////                    * (point.longitude - pi.longitude)
////                    / (pj.longitude - pi.longitude)
////                    + pi.latitude
////                if point.latitude < intersectLat {
////                    inside.toggle()
////                }
////            }
////            j = i
////        }
////        return inside
////    }
////}
//import Foundation
//import CoreLocation
//import Combine
//
//class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
//    static let shared = LocationService()
//    
//    private let manager = CLLocationManager()
//    
//    @Published var currentLocation: CLLocationCoordinate2D?
//    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
//    
//    override init() {
//        super.init()
//        manager.delegate = self
//        manager.desiredAccuracy = kCLLocationAccuracyBest
//        manager.requestWhenInUseAuthorization()
//    }
//    
//    func requestLocation() {
//        // Use startUpdatingLocation instead of requestLocation
//        // requestLocation() is unreliable in simulator
//        manager.startUpdatingLocation()
//        
//        // Stop after 5 seconds to save battery
//        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
//            self?.manager.stopUpdatingLocation()
//        }
//    }
//    
//    func startUpdating() {
//        manager.startUpdatingLocation()
//    }
//    
//    func stopUpdating() {
//        manager.stopUpdatingLocation()
//    }
//    
//    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
//        guard let location = locations.last else { return }
//        DispatchQueue.main.async {
//            self.currentLocation = location.coordinate
//            print("📍 Location updated: \(location.coordinate.latitude), \(location.coordinate.longitude)")
//        }
//    }
//    
//    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
//        DispatchQueue.main.async {
//            self.authorizationStatus = status
//            print("📍 Auth status: \(status.rawValue)")
//            if status == .authorizedWhenInUse || status == .authorizedAlways {
//                self.manager.startUpdatingLocation()
//            }
//        }
//    }
//    
//    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
//        print("📍 Location error: \(error.localizedDescription)")
//        
//        // Fallback: use default coordinates for simulator testing
//        #if targetEnvironment(simulator)
//        DispatchQueue.main.async {
//            if self.currentLocation == nil {
//                self.currentLocation = CLLocationCoordinate2D(latitude: 25.2048, longitude: 55.2708)
//                print("📍 Using simulator fallback location")
//            }
//        }
//        #endif
//    }
//    
//    // MARK: - Point-in-Polygon Geofence Check
//    static func isPointInsidePolygon(point: CLLocationCoordinate2D, polygon: [CLLocationCoordinate2D]) -> Bool {
//        let n = polygon.count
//        guard n >= 3 else { return false }
//        
//        var inside = false
//        var j = n - 1
//        for i in 0..<n {
//            let pi = polygon[i]
//            let pj = polygon[j]
//            if (pi.longitude > point.longitude) != (pj.longitude > point.longitude) {
//                let intersectLat = (pj.latitude - pi.latitude) * (point.longitude - pi.longitude) / (pj.longitude - pi.longitude) + pi.latitude
//                if point.latitude < intersectLat {
//                    inside.toggle()
//                }
//            }
//            j = i
//        }
//        return inside
//    }
////}
//
//import Foundation
//import CoreLocation
//import Combine
//
//class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
//    static let shared = LocationService()
//
//    private let manager = CLLocationManager()
//
//    @Published var currentLocation: CLLocationCoordinate2D?
//    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
//
//    override init() {
//        super.init()
//        manager.delegate = self
//        manager.desiredAccuracy = kCLLocationAccuracyBest
//        manager.requestWhenInUseAuthorization()
//    }
//
//    func requestLocation() {
//        // Use startUpdatingLocation instead of requestLocation
//        // requestLocation() is unreliable in simulator
//        manager.startUpdatingLocation()
//
//        // Stop after 5 seconds to save battery
//        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
//            self?.manager.stopUpdatingLocation()
//        }
//    }
//
//    func startUpdating() {
//        manager.startUpdatingLocation()
//    }
//
//    func stopUpdating() {
//        manager.stopUpdatingLocation()
//    }
//
//    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
//        guard let location = locations.last else { return }
//        DispatchQueue.main.async {
//            self.currentLocation = location.coordinate
//            print("📍 Location updated: \(location.coordinate.latitude), \(location.coordinate.longitude)")
//        }
//    }
//
//    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
//        DispatchQueue.main.async {
//            self.authorizationStatus = status
//            print("📍 Auth status changed: \(status.rawValue)")
//            if status == .authorizedWhenInUse || status == .authorizedAlways {
//                self.manager.startUpdatingLocation()
//            }
//        }
//    }
//
//    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
//        print("📍 Location error: \(error.localizedDescription)")
//
//        // Fallback: use default coordinates for simulator testing
//        #if targetEnvironment(simulator)
//        DispatchQueue.main.async {
//            if self.currentLocation == nil {
//                self.currentLocation = CLLocationCoordinate2D(latitude: 25.2048, longitude: 55.2708)
//                print("📍 Using simulator fallback location: 25.2048, 55.2708")
//            }
//        }
//        #endif
//    }
//
//    // MARK: - Point-in-Polygon Geofence Check
//    static func isPointInsidePolygon(point: CLLocationCoordinate2D, polygon: [CLLocationCoordinate2D]) -> Bool {
//        let n = polygon.count
//        guard n >= 3 else { return false }
//
//        var inside = false
//        var j = n - 1
//        for i in 0..<n {
//            let pi = polygon[i]
//            let pj = polygon[j]
//            if (pi.longitude > point.longitude) != (pj.longitude > point.longitude) {
//                let intersectLat = (pj.latitude - pi.latitude) * (point.longitude - pi.longitude) / (pj.longitude - pi.longitude) + pi.latitude
//                if point.latitude < intersectLat {
//                    inside.toggle()
//                }
//            }
//            j = i
//        }
//        return inside
//    }
//}

import Foundation
import CoreLocation
import Combine

class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = LocationService()
    private let manager = CLLocationManager()

    // ═══════════════════════════════════════════════════════════════
    // FIX #2: Sri Lanka default coordinates
    // Used as fallback when simulator doesn't provide location
    // ═══════════════════════════════════════════════════════════════
    static let sriLankaDefault = CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612) // Colombo

    @Published var currentLocation: CLLocationCoordinate2D?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var locationError: String?

    private var hasReceivedLocation = false
    private var fallbackTimer: Timer?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5
    }

    func requestLocation() {
        print("📍 Requesting location...")
        locationError = nil
        hasReceivedLocation = false

        // Request permission first
        let status = manager.authorizationStatus
        if status == .notDetermined {
            manager.requestWhenInUseAuthorization()
            return // Will be called again from didChangeAuthorization
        }

        if status == .denied || status == .restricted {
            print("📍 Location permission denied, using Sri Lanka default")
            useFallbackLocation()
            return
        }

        // Start updating
        manager.startUpdatingLocation()

        // ═══════════════════════════════════════════════════════════
        // FIX: Set a fallback timer - if no location received
        // within 3 seconds, use Sri Lanka default.
        // This fixes the simulator issue where no location arrives
        // even when Custom Location is set in Features menu.
        // ═══════════════════════════════════════════════════════════
        fallbackTimer?.invalidate()
        fallbackTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { [weak self] _ in
            guard let self = self, !self.hasReceivedLocation else { return }
            print("📍 Location timeout - using fallback")
            self.useFallbackLocation()
        }
    }

    func startUpdating() {
        manager.startUpdatingLocation()
    }

    func stopUpdating() {
        manager.stopUpdatingLocation()
        fallbackTimer?.invalidate()
    }

    private func useFallbackLocation() {
        DispatchQueue.main.async {
            if self.currentLocation == nil {
                // Use Sri Lanka default
                self.currentLocation = LocationService.sriLankaDefault
                print("📍 Fallback location set: \(LocationService.sriLankaDefault.latitude), \(LocationService.sriLankaDefault.longitude)")
                self.locationError = "Using default location (Colombo, Sri Lanka). Set custom location in Simulator → Features → Location."
            }
        }
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        hasReceivedLocation = true
        fallbackTimer?.invalidate()

        DispatchQueue.main.async {
            self.currentLocation = location.coordinate
            self.locationError = nil
            print("📍 Location updated: \(location.coordinate.latitude), \(location.coordinate.longitude)")
        }

        // Stop after getting a good fix to save battery
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.manager.stopUpdatingLocation()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async {
            self.authorizationStatus = manager.authorizationStatus
            print("📍 Auth status changed: \(manager.authorizationStatus.rawValue)")

            switch manager.authorizationStatus {
            case .authorizedWhenInUse, .authorizedAlways:
                self.requestLocation()
            case .denied, .restricted:
                self.useFallbackLocation()
            default:
                break
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("📍 Location error: \(error.localizedDescription)")
        // Always use fallback on error
        useFallbackLocation()
    }

    // MARK: - Point-in-Polygon Geofence Check
    static func isPointInsidePolygon(point: CLLocationCoordinate2D, polygon: [CLLocationCoordinate2D]) -> Bool {
        let n = polygon.count
        guard n >= 3 else { return false }
        var inside = false
        var j = n - 1
        for i in 0..<n {
            let pi = polygon[i]
            let pj = polygon[j]
            if (pi.longitude > point.longitude) != (pj.longitude > point.longitude) {
                let intersectLat = (pj.latitude - pi.latitude)
                    * (point.longitude - pi.longitude)
                    / (pj.longitude - pi.longitude)
                    + pi.latitude
                if point.latitude < intersectLat {
                    inside.toggle()
                }
            }
            j = i
        }
        return inside
    }
}
