//
//  ListaNotasCDController.swift
//  NotasCoreData_Parte1
//
//  Created by Carlos Alfredo Call on 10/2/26.
//

import UIKit
import CoreData

final class ListaNotasCDController: UITableViewController, NSFetchedResultsControllerDelegate {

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

        //  Para secciones por inicial, ordenamos por texto (NO por fecha)
        request.sortDescriptors = [
            NSSortDescriptor(key: "texto", ascending: true)
        ]

        //  Agrupar por la propiedad calculada "inicial" (Nota+Custom.swift)
        frc = NSFetchedResultsController(fetchRequest: request,
                                         managedObjectContext: context,
                                         sectionNameKeyPath: "inicial",
                                         cacheName: nil)

        frc.delegate = self

        do {
            try frc.performFetch()
            print("Notas CD -> \(frc.fetchedObjects?.count ?? 0) notas")
            tableView.reloadData()
        } catch {
            print("Error performFetch:", error)
        }
    }

    // MARK: - UITableViewDataSource

    override func numberOfSections(in tableView: UITableView) -> Int {
        frc.sections?.count ?? 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        frc.sections?[section].numberOfObjects ?? 0
    }

    //  Título de la sección (A, B, C...)
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        frc.sections?[section].name
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "MiCeldaCD", for: indexPath)
        let nota = frc.object(at: indexPath)

        let texto = (nota.texto ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        cell.textLabel?.numberOfLines = 0
        cell.textLabel?.text = texto.isEmpty ? "(sin texto)" : texto

        return cell
    }

    // MARK: - Swipe to delete

    override func tableView(_ tableView: UITableView,
                            commit editingStyle: UITableViewCell.EditingStyle,
                            forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let nota = frc.object(at: indexPath)
            context.delete(nota)

            do {
                try context.save()
            } catch {
                print("Error borrando Nota:", error)
                context.rollback()
            }
        }
    }

    // MARK: - NSFetchedResultsControllerDelegate

    func controllerWillChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        tableView.beginUpdates()
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        tableView.endUpdates()
    }

    func controller(_ controller: NSFetchedResultsController<NSFetchRequestResult>,
                    didChange anObject: Any,
                    at indexPath: IndexPath?,
                    for type: NSFetchedResultsChangeType,
                    newIndexPath: IndexPath?) {

        switch type {
        case .insert:
            if let newIndexPath = newIndexPath {
                tableView.insertRows(at: [newIndexPath], with: .automatic)
            }
        case .delete:
            if let indexPath = indexPath {
                tableView.deleteRows(at: [indexPath], with: .automatic)
            }
        case .update:
            if let indexPath = indexPath {
                tableView.reloadRows(at: [indexPath], with: .automatic)
            }
        case .move:
            if let indexPath = indexPath {
                tableView.deleteRows(at: [indexPath], with: .automatic)
            }
            if let newIndexPath = newIndexPath {
                tableView.insertRows(at: [newIndexPath], with: .automatic)
            }
        @unknown default:
            break
        }
    }

    func controller(_ controller: NSFetchedResultsController<NSFetchRequestResult>,
                    didChange sectionInfo: NSFetchedResultsSectionInfo,
                    atSectionIndex sectionIndex: Int,
                    for type: NSFetchedResultsChangeType) {

        switch type {
        case .insert:
            tableView.insertSections(IndexSet(integer: sectionIndex), with: .automatic)
        case .delete:
            tableView.deleteSections(IndexSet(integer: sectionIndex), with: .automatic)
        default:
            break
        }
    }
}

