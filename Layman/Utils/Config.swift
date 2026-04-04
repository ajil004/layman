//
//  Config.swift
//  Layman
//
//  Created by AJIL A on 03/04/26.
//

import SwiftUI

import Foundation

struct Config {
    
    static var supabaseUrl: String {
        readValue("SUPABASE_URL") ?? ""
    }
    
    static var supabaseKey: String {
        readValue("SUPABASE_ANON_KEY") ?? ""
    }
    
    static var newsDataApiKey: String {
        readValue("NEWSDATA_API_KEY") ?? ""
    }
    
    static var groqApiKey: String {
        readValue("GROQ_API_KEY") ?? ""
    }
    
 
    
    private static func readValue(_ key: String) -> String? {
        if let env = ProcessInfo.processInfo.environment[key], !env.isEmpty {
            return env
        }
        if let value = Bundle.main.object(forInfoDictionaryKey: key) as? String, !value.isEmpty {
            return value
        }
        return nil
    }
}
