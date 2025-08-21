//
//  CurrenciesListSingalTonClass.swift
//  CurrencyConverter
//
//  Created by Zencolor on 06/02/24.
//

import Foundation

class GlobalCurrenciesData{
    static let shared = GlobalCurrenciesData()
    var globalCurrenciesList: [currenciesDataModel] = []
    private init(){
    }
}
