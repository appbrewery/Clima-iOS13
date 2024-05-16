//
//  WeatherManager.swift
//  Clima
//
//  Created by Apple on 02/04/24.
//  Copyright © 2024 App Brewery. All rights reserved.
//

import Foundation


protocol WeatherManagerDelegate {
    func didUpdateWeather(_ weatherManager: WeatherManager, weather: WeatherModel)
    func didFailWithError(error: Error)
}


struct WeatherManager {
    let weatherUrl = "https://api.openweathermap.org/data/2.5/weather?appid=2fd7b32644704492ca30b84bb95736ba&units=metric&"
    var delegate: WeatherManagerDelegate?
    func FetchWeather(cityName: String) {
        let urlString = "\(weatherUrl)q=\(cityName)"
        print(urlString)
        performRequest(with: urlString)
    }
    func performRequest(with urlString: String) {
//        Create a Url
        if let url = URL(string: urlString){
//            2. create a URLSession
            let session  = URLSession(configuration: .default)
//            Give the session a task
           let task =  session.dataTask(with: url) { (data, response, error) in
               if error != nil {
                   delegate?.didFailWithError(error: error!)
                   print(error!)
                   return
               }
               if let safeData = data{
                   print("Safe Data")
//                   print()
                   if let weather =   self.parseJSon(safeData){
                       print(weather)
                       self.delegate?.didUpdateWeather(self, weather: weather)
//                       let weatherVC = WeatherViewController()
//                       weatherVC.didUpdateWeather(weather: weather)
                   }
               }
                
            }
            task.resume()
            
        }
       
        
    }
    func parseJSon(_ weatherData : Data) -> WeatherModel?{
        let decoder = JSONDecoder()
        do {
            print("parseJSon")
            let decoderData = try decoder.decode(WeatherData.self, from: weatherData)
            print(decoderData)
            let id = decoderData.weather[0].id
            let temp = decoderData.main.temp
            let name = decoderData.name
            let weather = WeatherModel(conditionId: id, cityName: name, temperature: temp)
            print(weather.conditionName)
            print(weather.tempertureString)
            return weather
            
        } catch  {
            print("parseJSon error")
            print(error)
            delegate?.didFailWithError(error: error)
            return nil
        }
        
        
    }
    
}
