//
//  Nota+Custom.swift
//  NotasCoreData_Parte1
//
//  Created by Carlos Alfredo Call on 10/2/26.
//

import Foundation
import CoreData

extension Nota {
    @objc var inicial: String? {
        guard let t = self.contenido?.trimmingCharacters(in: .whitespacesAndNewlines),
              !t.isEmpty else { return nil }
        return String(t.prefix(1)).uppercased()
    }
}
