//
//  ListaNotasController.swift
//  NotasCoreData_Parte1
//
//  Created by Carlos Alfredo Call on 8/2/26.
//

import UIKit
import CoreData

final class ListaNotasController: UITableViewController {

    // Conecta el botón "+" del NavigationItem a este IBAction
    @IBAction func nuevaLibretaTapped(_ sender: UIBarButtonItem) {
        nuevaLibreta()
    }

    // Contexto Core Data
    private var context: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }

    private var listaNotas: [Nota] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Notas"

        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        cargarNotas()

        // DEBUG (temporal): para confirmar que se crean libretas
        imprimirLibretasEnConsola()
    }

    private func cargarNotas() {
        let request: NSFetchRequest<Nota> = Nota.fetchRequest()

        // Si tienes atributo fecha en Nota y quieres ordenar:
        // request.sortDescriptors = [NSSortDescriptor(key: "fecha", ascending: false)]

        do {
            listaNotas = try context.fetch(request)
            tableView.reloadData()
        } catch {
            print("Error fetch Nota:", error)
        }
    }

    // MARK: - Crear Libreta (Alert + Core Data)

    private func nuevaLibreta() {
        let alert = UIAlertController(
            title: "Nueva libreta",
            message: "Escribe el nombre para la nueva libreta",
            preferredStyle: .alert
        )

        alert.addTextField { tf in
            tf.placeholder = "Nombre"
            tf.autocapitalizationType = .sentences
        }

        let cancelar = UIAlertAction(title: "Cancelar", style: .cancel)

        let crear = UIAlertAction(title: "Crear", style: .default) { [weak self] _ in
            guard let self = self else { return }

            let nombreRaw = alert.textFields?.first?.text ?? ""
            let nombre = nombreRaw.trimmingCharacters(in: .whitespacesAndNewlines)

            if nombre.isEmpty {
                // Si quieres, puedes mostrar aviso, pero con esto basta
                print(" Nombre vacío: no se crea libreta")
                return
            }

            // 1) Crear objeto Libreta
            let libreta = Libreta(context: self.context)
            libreta.nombre = nombre

            // 2) Guardar en Core Data
            do {
                try self.context.save()
                print(" Libreta guardada:", nombre)
            } catch {
                print(" Error guardando Libreta:", error)
                self.context.rollback()

                let errAlert = UIAlertController(
                    title: "Error",
                    message: "No se pudo guardar la libreta.",
                    preferredStyle: .alert
                )
                errAlert.addAction(UIAlertAction(title: "OK", style: .default))
                self.present(errAlert, animated: true)
            }
        }

        alert.addAction(cancelar)
        alert.addAction(crear)

        present(alert, animated: true)
    }

    private func imprimirLibretasEnConsola() {
        let request: NSFetchRequest<Libreta> = Libreta.fetchRequest()
        do {
            let libretas = try context.fetch(request)
            let nombres = libretas.compactMap { $0.nombre }
            print(" Libretas (\(nombres.count)):", nombres)
        } catch {
            print("Error fetch Libreta:", error)
        }
    }

    // MARK: - UITableViewDataSource

    override func numberOfSections(in tableView: UITableView) -> Int { 1 }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        listaNotas.count
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "MiCelda", for: indexPath)

        let nota = listaNotas[indexPath.row]
        let texto = (nota.texto ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        cell.textLabel?.numberOfLines = 0
        cell.textLabel?.lineBreakMode = .byWordWrapping
        cell.textLabel?.text = texto.isEmpty ? "(sin texto)" : texto

        // (Para más adelante) mostrar nombre de libreta en el detalle si cambias la celda a "Subtitle"
        // cell.detailTextLabel?.text = nota.libreta?.nombre ?? ""

        return cell
    }

    // MARK: - UITableViewDelegate

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

