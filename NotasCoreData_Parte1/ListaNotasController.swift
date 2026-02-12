//
//  ListaNotasController.swift
//  NotasCoreData_Parte1
//
//  Created by Carlos Alfredo Call on 8/2/26.
//

import UIKit
import CoreData

final class ListaNotasController: UITableViewController, UISearchResultsUpdating {

    // MARK: - Search
    private let searchController = UISearchController(searchResultsController: nil)
    private let throttler = Throttler(minimumDelay: 0.5)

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

        // UISearchController (barra de búsqueda)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Buscar texto"
        searchController.searchBar.sizeToFit()
        tableView.tableHeaderView = searchController.searchBar
        definesPresentationContext = true
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        cargarNotas()
    }

    // MARK: - Cargar / Buscar Notas

    private func cargarNotas() {
        fetchNotas(filtro: nil)
    }

    private func fetchNotas(filtro texto: String?) {
        let request: NSFetchRequest<Nota> = Nota.fetchRequest()

        // Orden inverso por fecha: más reciente -> más antigua
        request.sortDescriptors = [
            NSSortDescriptor(key: "fecha", ascending: false)
        ]

        let q = (texto ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        if !q.isEmpty {
            // CONTAINS[cd] => no distingue mayúsculas/minúsculas ni tildes
            request.predicate = NSPredicate(format: "texto CONTAINS[cd] %@", q)
        } else {
            request.predicate = nil
        }

        do {
            listaNotas = try context.fetch(request)
            tableView.reloadData()
        } catch {
            print("Error fetchNotas:", error)
        }
    }

    // Se llama cada vez que cambia el texto de búsqueda (con throttling)
    func updateSearchResults(for searchController: UISearchController) {
        throttler.throttle { [weak self] in
            guard let self = self else { return }
            self.fetchNotas(filtro: searchController.searchBar.text)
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

            guard !nombre.isEmpty else {
                print("Nombre vacío: no se crea libreta")
                return
            }

            let libreta = Libreta(context: self.context)
            libreta.nombre = nombre

            do {
                try self.context.save()
                print("Libreta guardada:", nombre)
            } catch {
                print("Error guardando Libreta:", error)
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

    // MARK: - UITableViewDataSource

    override func numberOfSections(in tableView: UITableView) -> Int { 1 }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        listaNotas.count
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "MiCelda", for: indexPath)

        let nota = listaNotas[indexPath.row]
        let texto = (nota.contenido ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        cell.textLabel?.numberOfLines = 0
        cell.textLabel?.lineBreakMode = .byWordWrapping
        cell.textLabel?.text = texto.isEmpty ? "(sin texto)" : texto

        return cell
    }

    // MARK: - UITableViewDelegate

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

