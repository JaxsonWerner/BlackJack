//
//  ContentView.swift
//  BlackJack
//
//  Created by Jaxson Werner on 11/17/25.
//

import SwiftUI

struct ContentView: View {
    @State private var chips = 1000
    @State private var dealerCards = Array(repeating: "", count: 2)
    @State private var playerCards = Array(repeating: "", count: 2)
    @State private var cards = ["1D", "1H", "1C", "1S","2D", "2H", "2C", "2S","3D", "3H", "3C", "3S","4D", "4H", "4C", "4S","5D", "5H", "5C", "5S","6D", "6H", "6C", "6S","7D", "7H", "7C", "7S","8D", "8H", "8C", "8S","9D", "9H", "9C", "9S","10D", "10H", "10C", "10S","11D", "11H", "11C", "11S","12D", "12H", "12C", "12S","13D", "13H", "13C", "13S","1D", "1H", "1C", "1S","2D", "2H", "2C", "2S","3D", "3H", "3C", "3S","4D", "4H", "4C", "4S","5D", "5H", "5C", "5S","6D", "6H", "6C", "6S","7D", "7H", "7C", "7S","8D", "8H", "8C", "8S","9D", "9H", "9C", "9S","10D", "10H", "10C", "10S","11D", "11H", "11C", "11S","12D", "12H", "12C", "12S","13D", "13H", "13C", "13S"]
    @State private var dealt = false
    @State private var randomValue = 0
    @State private var newDeck = false
    @State private var playerTotal = 0
    @State private var playerBusted = false
    @State private var playerAces = 0
    
    var body: some View {
        VStack {
            Text("Blackjack")
                .font(Font.largeTitle)
                .padding()
            Text("Chips: \(chips)")
                .font(Font.title)
                .padding()
            Text("Dealer")
                .font(Font.largeTitle)
            HStack(){
                if(dealt == true){
                    Image("Back")
                        .resizable()
                        .frame(width: 100, height: 100)
                    Image("\(dealerCards[1])")
                        .resizable()
                        .frame(width: 100, height: 100)
                }
            }
            VStack{
                Text("Player")
                    .font(Font.largeTitle)
                    .padding()
                HStack(){
                    ForEach(playerCards, id: \.self) { card in
                        Image(card)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)
                    } //chatgpt helped me with this
                    
                }
                
            }
            HStack{
                Button("deal"){
                    deal()
                }
                Button("hit"){
                    playerCards.append(drawCard())
                    checkBust()
                }
            }
            .alert("The deck was reshuffled", isPresented: $playerBusted) {
                Button("OK") {
                    withAnimation {
                        cards = ["1D", "1H", "1C", "1S","2D", "2H", "2C", "2S","3D", "3H", "3C", "3S","4D", "4H", "4C", "4S","5D", "5H", "5C", "5S","6D", "6H", "6C", "6S","7D", "7H", "7C", "7S","8D", "8H", "8C", "8S","9D", "9H", "9C", "9S","10D", "10H", "10C", "10S","11D", "11H", "11C", "11S","12D", "12H", "12C", "12S","13D", "13H", "13C", "13S","1D", "1H", "1C", "1S","2D", "2H", "2C", "2S","3D", "3H", "3C", "3S","4D", "4H", "4C", "4S","5D", "5H", "5C", "5S","6D", "6H", "6C", "6S","7D", "7H", "7C", "7S","8D", "8H", "8C", "8S","9D", "9H", "9C", "9S","10D", "10H", "10C", "10S","11D", "11H", "11C", "11S","12D", "12H", "12C", "12S","13D", "13H", "13C", "13S"]
                        newDeck = false
                    }
                }
            }
            .alert("You Busted", isPresented: $playerBusted) {
                Button("I'll be better") {
                    withAnimation {
                        playerTotal = 0
                        playerCards.removeAll()
                    }
                }
            }
        }
        Spacer()
    }
    func drawCard() -> String {
        let index = Int.random(in: 0..<cards.count)
        let card = cards[index]
        cards.remove(at: index)
        return card
    }
    
    func deal() {
        dealerCards[0] = drawCard()
        dealerCards[1] = drawCard()
        playerCards[0] = drawCard()
        playerCards[1] = drawCard()
        dealt = true
        if(cards.count == 0){
            newDeck = true
        }
    }
    func value(a: String) -> Int?{ // google showed me how to get an optional int
        return Int(a.dropLast()) //used google to find .dropLast
    }
    func checkBust() {
        for card in playerCards {
            playerTotal += value(a: card)!
            if card.dropLast() == "1"{
                playerAces += 1
            }
        }
        while playerTotal > 21 && playerAces > 0 {
                playerTotal -= 10
                playerAces -= 1
            }
        if(playerTotal > 21){
            playerBusted = true
        }
    }
}

#Preview {
    ContentView()
}
