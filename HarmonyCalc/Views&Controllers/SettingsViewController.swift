//
//  SettingsViewController.swift
//  HarmonyCalc
//
//  Created by ASM on 11/20/26.
//  Copyright © 2026 ASM. All rights reserved.
//

import UIKit

final class SettingsViewController: UITableViewController {
    let defaults: Defaults

    init(defaults: Defaults) {
        self.defaults = defaults
        super.init(style: .insetGrouped)
        title = "Settings"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    // MARK: Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 0
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 0
    }
}
