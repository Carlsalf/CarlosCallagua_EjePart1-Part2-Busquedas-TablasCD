//
//  ViewController.swift
//  NotasCoreData_Parte1
//
//  Created by Carlos Alfredo Call on 21/1/26.
//

import UIKit
import CoreData

final class ViewController: UIViewController {

    @IBOutlet weak var textoTextView: UITextView!
     
    
    private var context: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }

    private let placeholder = "Escribe tu nota..."

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Nueva"

        // UI básica
        textoTextView.layer.cornerRadius = 10
        textoTextView.clipsToBounds = true

        // Placeholder simple
        if (textoTextView.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            textoTextView.text = placeholder
            textoTextView.textColor = .secondaryLabel
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Entra al teclado cuando abras "Nueva"
        if textoTextView.textColor == .secondaryLabel {
            textoTextView.becomeFirstResponder()
        }
    }

    @IBAction func guardarTapped(_ sender: UIButton) {
        let raw = textoTextView.text ?? ""
        let texto = raw.trimmingCharacters(in: .whitespacesAndNewlines)

        // Evita guardar el placeholder o vacío
        if texto.isEmpty || (textoTextView.textColor == .secondaryLabel) {
            // Si prefieres permitir vacío, elimina este return
            return
        }

        let nota = Nota(context: context)
        nota.contenido = texto

        do {
            try context.save()

            // Limpia y vuelve a la lista
            textoTextView.text = ""
            textoTextView.textColor = .label
            view.endEditing(true)
            tabBarController?.selectedIndex = 0

        } catch {
            print("Error guardando Nota:", error)

            let alert = UIAlertController(
                title: "Error",
                message: "No se pudo guardar la nota.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }

    @IBAction func limpiarTapped(_ sender: UIButton) {
        textoTextView.text = ""
        textoTextView.textColor = .label
        textoTextView.becomeFirstResponder()
    }
}

// MARK: - UITextViewDelegate (placeholder)
extension ViewController: UITextViewDelegate {

    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == .secondaryLabel {
            textView.text = ""
            textView.textColor = .label
        }
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        if (textView.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            textView.text = placeholder
            textView.textColor = .secondaryLabel
        }
    }
}

