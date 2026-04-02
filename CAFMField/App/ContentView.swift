////
////  ContentView.swift
////  CAFMField
////draw
////  Created by COBSC242-045 on 2026-04-02.
////
//
//import SwiftUI
//
//struct ContentView: View {
//    var body: some View {
//        VStack {
//            Image(systemName: "globe")
//                .imageScale(.large)
//                .foregroundStyle(.tint)
//            Text("Hello, world!")
//        }
//        .padding()
//    }
//}
//
//#Preview {
//    ContentView()
//}


import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        Group {
            if authVM.isLoading {
                LaunchScreenView()
            } else if let user = authVM.currentUser {
                switch user.role {
                case .supervisor:
                    SupervisorTabView()
                        .environmentObject(authVM)
                case .technician:
                    TechnicianTabView()
                        .environmentObject(authVM)
                case .tenant:
                    TenantTabView()
                        .environmentObject(authVM)
                }
            } else {
                LoginView()
                    .environmentObject(authVM)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authVM.currentUser?.id)
    }
}

struct LaunchScreenView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "wrench.and.screwdriver.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(.tint)
                Text("CAFM Field")
                    .font(.title.bold())
                ProgressView()
                    .padding(.top, 8)
            }
        }
    }
}
