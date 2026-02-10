//
//  NuevaController.swift
//  NotasCoreData_Parte1
//
//  Created by Carlos Alfredo Call on 10/2/26.
//

import UIKit
import CoreData

final class NuevaController: UIViewController {

    @IBOutlet weak var textoTextView: UITextView!

    private var context: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate)
            .persistentContainer.viewContext
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Nueva libreta"
    }

    @IBAction func guardarTapped(_ sender: UIButton) {
        let nombre = (textoTextView.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !nombre.isEmpty else { return }

        let libreta = Libreta(context: context)
        libreta.nombre = nombre

        do {
            try context.save()
            print("Libreta guardada:", libreta.nombre ?? "")
            dismiss(animated: true)
        } catch {
            print("Error guardando libreta:", error)
            context.rollback()
        }
    }

    @IBAction func limpiarTapped(_ sender: UIButton) {
        textoTextView.text = ""
    }
}

