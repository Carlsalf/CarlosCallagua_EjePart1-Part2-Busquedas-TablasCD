//
//  Nota+Custom.swift
//  NotasCoreData_Parte1
//
//  Created by Carlos Alfredo Call on 10/2/26.
//

import Foundation

extension Nota {
    // Devuelve la primera letra del texto (para secciones)
    @objc var inicial: String? {
        guard let t = texto?.trimmingCharacters(in: .whitespacesAndNewlines),
              let first = t.first else { return nil }
        return String(first).uppercased()
    }
}
