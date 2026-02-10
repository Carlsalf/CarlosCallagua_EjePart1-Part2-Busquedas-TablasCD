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

        let request: NSFetchRequest<Nota> = Nota.fetchRequest()

        // IMPORTANTE: FRC requiere orden
        request.sortDescriptors = [
            NSSortDescriptor(key: "fecha", ascending: false)
        ]

        frc = NSFetchedResultsController(
            fetchRequest: request,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: "NotasCDCache"
        )

        do {
            try frc.performFetch()

            // LISTADO PROVISIONAL EN CONSOLA
            let resultados = frc.fetchedObjects ?? []
            print("Notas (FRC): \(resultados.count)")
            for n in resultados {
                print("-", (n.texto ?? "(sin texto)"))
            }
        } catch {
            print("Error performFetch FRC:", error)
        }
    }
}
