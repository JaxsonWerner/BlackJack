//
//  ContentView.swift
//  BlackJack
//
//  Created by Jaxson Werner on 11/17/25.
//

import SwiftUI

struct ContentView: View {
    @State private var chipsTotal = 1000
    @State private var chipsBet = 0.0
    @State private var dealerCards = Array(repeating: "", count: 2)
    @State private var playerCards = Array(repeating: "", count: 2)
    @State private var cards = ["1D", "1H", "1C", "1S","2D", "2H", "2C", "2S","3D", "3H", "3C", "3S","4D", "4H", "4C", "4S","5D", "5H", "5C", "5S","6D", "6H", "6C", "6S","7D", "7H", "7C", "7S","8D", "8H", "8C", "8S","9D", "9H", "9C", "9S","10D", "10H", "10C", "10S","11D", "11H", "11C", "11S","12D", "12H", "12C", "12S","13D", "13H", "13C", "13S","1D", "1H", "1C", "1S","2D", "2H", "2C", "2S","3D", "3H", "3C", "3S","4D", "4H", "4C", "4S","5D", "5H", "5C", "5S","6D", "6H", "6C", "6S","7D", "7H", "7C", "7S","8D", "8H", "8C", "8S","9D", "9H", "9C", "9S","10D", "10H", "10C", "10S","11D", "11H", "11C", "11S","12D", "12H", "12C", "12S","13D", "13H", "13C", "13S"]
    @State private var dealt = false
    @State private var randomValue = 0
    @State private var playerTotal = 0
    @State private var playerAces = 0
    @State private var dealerTotal = 0
    @State private var dealerAces = 0
    @State private var activeAlert: GameAlert?
    @State private var standVar = false
    @State private var bustVar = false
    enum GameAlert: Identifiable {
        case deckReshuffled
        case playerBust
        case dealerBust
        case playerBlackjack
        case dealerBlackjack
        case playerWin
        case dealerWin
        case push

        var id: Int {
            hashValue
        }

        var title: String {
            switch self {
            case .deckReshuffled: return "The deck was reshuffled"
            case .playerBust: return "You Busted"
            case .dealerBust: return "Dealer Busted"
            case .playerBlackjack: return "BLACKJACK!!!"
            case .dealerBlackjack: return "Nooooo! Dealer Blackjack"
            case .playerWin: return "WINNER!!!"
            case .dealerWin: return "Sucks to Suck"
            case .push: return "Push"
            }
        }

        var buttonText: String {
            switch self {
            case .deckReshuffled: return "OK"
            case .playerBust: return "I'll be better"
            case .dealerBust: return "Yay"
            case .playerBlackjack: return "Let's Go!!!"
            case .dealerBlackjack: return "Try Again"
            case .playerWin: return "Let's Go!!!"
            case .dealerWin: return "Another One"
            case .push: return "Again"
            }
        }
    }
    @State private var dealerBJ = false

    var body: some View {
        ZStack{
            Image("Background")
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
            VStack {
                Text("Blackjack")
                    .font(Font.largeTitle)
                    .padding()
                    .foregroundStyle(.white)
                Text("Chips: \(chipsTotal)")
                    .font(Font.title)
                    .padding()
                    .foregroundStyle(.white)
                DealerView(dealerCards: dealerCards, standVar: standVar, dealerTotal: dealerTotal, dealt: dealt, dealerBJ: dealerBJ)
                Spacer()
                PlayerView(playerCards: playerCards, playerTotal: playerTotal)
                HStack{
                    if dealt == false{
                        Button("deal"){
                            deal()
                        }
                        .font(Font.title)
                        .frame(maxWidth: 75)
                        .background(Color.red).opacity(0.85)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .padding(.vertical, 12)
                        .padding(.horizontal, 10)
                        
                        
                    }
                    if dealt == true{
                        Button("hit"){
                            playerCards.append(drawCard())
                            checkBust()
                        }
                        .font(Font.title)
                        .frame(maxWidth: 75)
                        .background(Color.red).opacity(0.85)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .padding(.vertical, 12)
                        .padding(.horizontal, 5)
                        Button("stand"){
                            Task {
                                await stand()
                            }
                        }
                        .font(Font.title)
                        .frame(maxWidth: 75)
                        .background(Color.red).opacity(0.85)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .padding(.vertical, 12)
                        .padding(.horizontal, 5)
                        Button("double"){
                            Task {
                                await double()
                            }
                        }
                        .font(Font.title)
                        .frame(maxWidth: 100)
                        .background(Color.red).opacity(0.85)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .padding(.vertical, 12)
                        .padding(.horizontal, 5)
                    }
                }
                VStack{
                    Text("Chips Bet: \(chipsBet, specifier: "%.0f")")
                        .foregroundStyle(.white)
                    Slider(
                        value: Binding(
                            get: { chipsBet },
                            set: {
                                chipsBet = min(max(Double($0), 0), Double(chipsTotal - chipsTotal % 25))
                            }
                        ),
                        in: 0...Double(max(chipsTotal, 25)),
                        step: 25
                    )
                    .frame(width: 300)
                }
                .onChange(of: chipsTotal) { _, newValue in
                    // keep bet within valid range
                    chipsBet = min(chipsBet, Double(newValue - newValue % 25))
                    if chipsTotal == 0{
                        chipsTotal += 25
                    }
                }
                .alert(item: $activeAlert) { alertType in
                    Alert(
                        title: Text(alertType.title),
                        dismissButton: .default(Text(alertType.buttonText)) {
                            reset()
                        }
                    )
                }
                Spacer()
            }
        }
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
        playerScore()
        checkBlackJack()
        checkBust()
        if(cards.count <= 5){
            activeAlert = .deckReshuffled
        }
    }
    
    func value(a: String) -> Int?{ // google showed me how to get an optional int
        if a.dropLast() == "10" || a.dropLast() == "11" || a.dropLast() == "12" || a.dropLast() == "13" {
            return 10
        }
        if a.dropLast() == "1" {
            return 11
        }
        else{
            return Int(a.dropLast()) //used google to find .dropLast
        }
    }
    
    func playerScore(){
        playerTotal = 0
        playerAces = 0
        for card in playerCards {
            playerTotal += value(a: card)!
            if card.dropLast() == "1"{
                playerAces += 1
            }
        }
    }
    func dealerScore(){
        dealerTotal = 0
        dealerAces = 0
        for card in dealerCards where card != "" {
            dealerTotal += value(a: card)!
            if card.dropLast() == "1"{
                dealerAces += 1
            }
        }
    }
    
    func checkBust() {
        playerScore()
        while playerTotal > 21 && playerAces > 0{
            playerTotal -= 10
            playerAces -= 1
        }
        if(playerTotal > 21){
            chipsTotal -= Int(chipsBet)
            bustVar = true
            activeAlert = .playerBust
            return
        }
    }
    
    func dealerBust() {
        dealerScore()
        playerScore()
        while dealerTotal > 21 && dealerAces > 0{
            dealerTotal -= 10
            dealerAces -= 1
        }
        if(dealerTotal > 21){
            chipsTotal += Int(chipsBet)
            activeAlert = .dealerBust
            return
        }
    }
    
    
    func reset(){
        playerTotal = 0
        playerAces = 0
        dealerCards = Array(dealerCards.prefix(2))
        dealerCards[0] = ""
        dealerCards[1] = ""
        playerCards = Array(playerCards.prefix(2))
        playerCards[0] = ""
        playerCards[1] = ""
        dealt = false
        dealerTotal = 0
        dealerAces = 0
        standVar = false
        bustVar = false
    }
    
    func stand() async{
        standVar = true
        await dealerTurn()
        winner()
    }
    
    func dealerTurn() async{
        dealerScore()
        dealerBust()
        if dealerTotal > 17 {
            return
        }
        
            try? await Task.sleep(nanoseconds: 500_000_000) //chatgpt
            dealerCards.append(drawCard())
            await dealerTurn() //recersone but swift
        dealerBust()
        
    }
    
    func winner(){
        dealerScore()
        playerScore()
        checkBust()
        dealerBust()
        if dealerTotal > playerTotal && dealerTotal <= 21{
            activeAlert = .dealerWin
            chipsTotal -= Int(chipsBet)
            
        }
        if dealerTotal < playerTotal{
            activeAlert = .playerWin
            chipsTotal += Int(chipsBet)
        }
        if dealerTotal == playerTotal{
            activeAlert = .push
        }
    }
    
    func checkBlackJack(){
        playerScore()
        dealerScore()
        if playerTotal == 21{
            activeAlert = .playerBlackjack
            chipsTotal += Int(chipsBet * 3/2)
        }
        if dealerTotal == 21{
            activeAlert = .dealerBlackjack
            chipsTotal -= Int(chipsBet)
        }
    }
    func double() async{
        playerCards.append(drawCard())
        chipsBet *= 2
        checkBust()
        if bustVar == false{
            await stand()
        }
    }
}

#Preview {
    ContentView()
}
struct PlayerView: View {
    var playerCards: [String]
    var playerTotal: Int
    
    var body: some View {
        VStack {
            Text("Player")
                .font(Font.largeTitle)
                .padding()
                .foregroundStyle(.white)
            Text("Player Score: \(playerTotal)")
                .foregroundStyle(.white)
            HStack(){
                ForEach(playerCards, id: \.self) { card in
                    Image(card)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                } //chatgpt helped me with this
                
            }
            
        }
    }
}

struct DealerView: View {
    var dealerCards: [String]
    var standVar: Bool
    var dealerTotal: Int
    var dealt: Bool
    var dealerBJ: Bool
    
    var body: some View {
        VStack {
            Text("Dealer")
                .font(Font.largeTitle)
                .foregroundStyle(.white)
            if standVar == true{
                Text("Dealer Score: \(dealerTotal)")
                    .foregroundStyle(.white)
            }
            HStack(){
                if(dealt == true && standVar == false && dealerBJ == false){
                    Image("Back")
                        .resizable()
                        .frame(width: 75, height: 100)
                    Image("\(dealerCards[1])")
                        .resizable()
                        .frame(width: 75, height: 100)
                }
                if (dealt == true && (standVar == true || dealerBJ == true)){
                    ForEach(dealerCards, id: \.self) { card in
                        Image(card)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 75, height: 100)
                    }
                }
            }
        }
    }
}

