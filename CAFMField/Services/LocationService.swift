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
//}

import Foundation
import CoreLocation
import Combine

class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = LocationService()

    private let manager = CLLocationManager()

    @Published var currentLocation: CLLocationCoordinate2D?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.requestWhenInUseAuthorization()
    }

    func requestLocation() {
        // Use startUpdatingLocation instead of requestLocation
        // requestLocation() is unreliable in simulator
        manager.startUpdatingLocation()

        // Stop after 5 seconds to save battery
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            self?.manager.stopUpdatingLocation()
        }
    }

    func startUpdating() {
        manager.startUpdatingLocation()
    }

    func stopUpdating() {
        manager.stopUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        DispatchQueue.main.async {
            self.currentLocation = location.coordinate
            print("📍 Location updated: \(location.coordinate.latitude), \(location.coordinate.longitude)")
        }
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        DispatchQueue.main.async {
            self.authorizationStatus = status
            print("📍 Auth status changed: \(status.rawValue)")
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                self.manager.startUpdatingLocation()
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("📍 Location error: \(error.localizedDescription)")

        // Fallback: use default coordinates for simulator testing
        #if targetEnvironment(simulator)
        DispatchQueue.main.async {
            if self.currentLocation == nil {
                self.currentLocation = CLLocationCoordinate2D(latitude: 25.2048, longitude: 55.2708)
                print("📍 Using simulator fallback location: 25.2048, 55.2708")
            }
        }
        #endif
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
                let intersectLat = (pj.latitude - pi.latitude) * (point.longitude - pi.longitude) / (pj.longitude - pi.longitude) + pi.latitude
                if point.latitude < intersectLat {
                    inside.toggle()
                }
            }
            j = i
        }
        return inside
    }
}
