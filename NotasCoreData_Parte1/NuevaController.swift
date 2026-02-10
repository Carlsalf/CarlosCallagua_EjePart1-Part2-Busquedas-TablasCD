//
//  NuevaController.swift
//  NotasCoreData_Parte1
//
//  Created by Carlos Alfredo Call on 10/2/26.
//

import UIKit
import CoreData

final class NuevaLibretaViewController: UIViewController {

    @IBOutlet weak var textoTextView: UITextView!

    private var context: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate)
            .persistentContainer.viewContext
    }

    @IBAction func guardarTapped(_ sender: UIButton) {
        let libreta = Libreta(context: context)
        libreta.nombre = textoTextView.text

        do {
            try context.save()
            print("Libreta guardada:", libreta.nombre ?? "")
            dismiss(animated: true)
        } catch {
            print("Error guardando libreta:", error)
        }
    }

    @IBAction func limpiarTapped(_ sender: UIButton) {
        textoTextView.text = ""
    }
}
