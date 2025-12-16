//
//  CustomMenu.swift
//  Signature
//
//  Created by Вадим Игнатенко on 2.10.25.
//

import UIKit

final class CustomMenu: View {
    
    var buttons: [String] = [] {
        didSet {
            guard buttons != [] else { return }
            tableView.reloadData()
        }
    }
    
    var actionHandler: (Int) -> Void = { _ in }
    
    private lazy var tableView: UITableView = {
        let tv = UITableView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.layer.cornerRadius = 12
        tv.delegate = self
        tv.dataSource = self
        tv.isScrollEnabled = false
        tv.separatorStyle = .none
        tv.backgroundColor = .white
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tv.layer.borderWidth = 1
        tv.layer.borderColor = #colorLiteral(red: 0.6000000238, green: 0.6000000238, blue: 0.6000000238, alpha: 1)
        return tv
    }()
        
    override func setupContent() {
        addSubview(tableView)
    }
    
    override func setupLayout() {
        tableView.pinToSuperview()
    }
}

extension CustomMenu: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        buttons.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = buttons[indexPath.row]
        cell.textLabel?.textColor = .black
        cell.textLabel?.textAlignment = .left
        cell.selectionStyle = .none
        return cell
    }
}

extension CustomMenu: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.actionHandler(indexPath.row)
        removeFromSuperview()
    }
}
