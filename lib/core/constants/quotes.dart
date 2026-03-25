import 'dart:async';
import 'dart:math';

final List<String> quotes = [
  "Price is what you pay. Value is what you get. \n~Warren Buffett",
  "The stock market is filled with individuals who know the price of everything, but the value of nothing. \n~Philip Fisher",
  "In investing, what is comfortable is rarely profitable. \n~Robert Arnott",
  "Risk comes from not knowing what you are doing. \n~Warren Buffett",
  "Do not save what is left after spending, but spend what is left after saving. \n~Warren Buffett",
  "The four most dangerous words in investing are: ‘This time it’s different.’ \n~Sir John Templeton",
  "An investment in knowledge pays the best interest. \n~Benjamin Franklin",
  "Beware of little expenses; a small leak will sink a great ship. \n~Benjamin Franklin",
  "Know what you own, and know why you own it. \n~Peter Lynch",
  "The goal of a successful trader is to make the best trades. Money is secondary. \n~Alexander Elder",
  "It’s not whether you’re right or wrong that’s important, but how much money you make when you’re right and how much you lose when you’re wrong. \n~George Soros",
  "The individual investor should act consistently as an investor and not as a speculator. \n~Benjamin Graham",
  "The market is a device for transferring money from the impatient to the patient. \n~Warren Buffett",
  "Wide diversification is only required when investors do not understand what they are doing. \n~Warren Buffett",
  "Cash combined with courage in a time of crisis is priceless. \n~Warren Buffett",
  "Financial peace isn’t the acquisition of stuff. It’s learning to live on less than you make. \n~Dave Ramsey",
  "Don’t let the fear of losing be greater than the excitement of winning. \n~Robert Kiyosaki",
  "The rich invest in time, the poor invest in money. \n~Warren Buffett",
  "Money is a terrible master but an excellent servant. \n~P.T. Barnum",
  "If you don’t find a way to make money while you sleep, you will work until you die. \n~Warren Buffett",
  "Never depend on a single income. Make investments to create a second source. \n~Warren Buffett",
  "Successful investing takes time, discipline, and patience. \n~Warren Buffett",
  "Opportunities come infrequently. When it rains gold, put out the bucket, not the thimble. \n~Warren Buffett",
  "The biggest risk of all is not taking one. \n~Mellody Hobson",
  "Compound interest is the eighth wonder of the world. \n~Albert Einstein",
  "It’s not the man who has too little, but the man who craves more, that is poor. \n~Seneca",
  "Wealth consists not in having great possessions, but in having few wants. \n~Epictetus",
  "Every time you borrow money, you’re robbing your future self. \n~Nathan W. Morris",
  "A budget is telling your money where to go instead of wondering where it went. \n~Dave Ramsey",
  "The best investment you can make is in yourself. \n~Warren Buffett",
  "Formal education will make you a living; self-education will make you a fortune. \n~Jim Rohn",
  "Never spend your money before you have it. \n~Thomas Jefferson",
  "Empty pockets never held anyone back. Only empty heads and empty hearts can do that. \n~Norman Vincent Peale",
  "It’s not about having lots of money. It’s about knowing how to manage it. \n~Anonymous",
  "Money grows on the tree of persistence. \n~Japanese Proverb",
  "Do not put all your eggs in one basket. \n~Andrew Carnegie",
  "The intelligent investor is a realist who sells to optimists and buys from pessimists. \n~Benjamin Graham",
  "Time in the market beats timing the market. \n~Ken Fisher",
  "Someone’s sitting in the shade today because someone planted a tree a long time ago. \n~Warren Buffett",
  "The secret to wealth is simple: Find a way to do more for others than anyone else does. \n~Tony Robbins",
  "Frugality includes all the other virtues. \n~Cicero",
  "Money often costs too much. \n~Ralph Waldo Emerson",
  "The way to wealth depends on just two words: industry and frugality. \n~Benjamin Franklin",
  "Never test the depth of the river with both feet. \n~Warren Buffett",
  "Capital preservation is the first rule of investing. \n~Paul Tudor Jones",
  "If you cannot control your emotions, you cannot control your money. \n~Warren Buffett",
  "Luck is what happens when preparation meets opportunity. \n~Seneca",
  "The essence of investment management is the management of risks, not the management of returns. \n~Benjamin Graham",
  "Great investors are not born, they are made through discipline and experience. \n~Ray Dalio",
  "Wealth is the ability to fully experience life. \n~Henry David Thoreau"
];

Stream<String> quoteStream({Duration interval = const Duration(minutes: 1)}) async* {
  final random = Random();

  // emit pertama langsung
  yield quotes[random.nextInt(quotes.length)];

  // lalu emit berkala
  await for (final _ in Stream.periodic(interval)) {
    yield quotes[random.nextInt(quotes.length)];
  }
}
