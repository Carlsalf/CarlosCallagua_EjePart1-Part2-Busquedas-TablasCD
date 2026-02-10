//
//  ListaNotasCDController.swift
//  NotasCoreData_Parte1
//
//  Created by Carlos Alfredo Call on 10/2/26.
//

import UIKit
import CoreData

final class ListaNotasCDController: UITableViewController {

    private var context: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }

    private var frc: NSFetchedResultsController<Nota>!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Notas CD"
        configurarFRC()
    }

    private func configurarFRC() {
        let request: NSFetchRequest<Nota> = Nota.fetchRequest()

        // IMPORTANTE: FRC exige sortDescriptors
        // Si tienes "fecha", usa fecha desc. Si no, usa texto asc.
        if Nota.entity().attributesByName["fecha"] != nil {
            request.sortDescriptors = [NSSortDescriptor(key: "fecha", ascending: false)]
        } else {
            request.sortDescriptors = [NSSortDescriptor(key: "texto", ascending: true)]
        }

        frc = NSFetchedResultsController(fetchRequest: request,
                                         managedObjectContext: context,
                                         sectionNameKeyPath: nil,
                                         cacheName: nil)

        do {
            try frc.performFetch()
            print("Notas CD -> \(frc.fetchedObjects?.count ?? 0) notas")
            tableView.reloadData()
        } catch {
            print("Error performFetch:", error)
        }
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        frc.sections?.count ?? 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        frc.sections?[section].numberOfObjects ?? 0
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MiCeldaCD", for: indexPath)
        let nota = frc.object(at: indexPath)
        cell.textLabel?.text = nota.texto ?? "(sin texto)"
        return cell
    }
}
