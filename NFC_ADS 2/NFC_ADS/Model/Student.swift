//
//  Student.swift
//  NFC_ADS
//
//  Created by André Contarelli Lima on 10/11/26.
//

import Foundation

/// Modelo de dados que representa um aluno.
/// Contém apenas o nome (pode ficar vazio) e o RA (8 dígitos).
struct Student: Identifiable, Codable {
    let id = UUID()
    var name: String
    var ra: String // Registro Acadêmico – 8 dígitos
}
