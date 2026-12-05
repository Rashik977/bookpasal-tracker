# BP-44: Seller's region (kathmandu, bhaktapur, lalitpur etc)

Source: https://github.com/Rashik977/bookpasal-tracker/issues/44

this needs to be shown in the book and the collection details for the self pay route as if the user is in Lalitpur and the book is in budanilkantha, then trying to get to that is very hard and might deter the users so showing just the region is a must and maybe we can add more regions to the system as well for more granual control over kathmandu, this needs to be plastered everywhere so don't just think in terms of just books sub item this needs to be shown in the cart, the checkout pages as well

add more to the dropdown and make the DSA to find the distance and show that distance in the UI

this will impact if the user changes their location since all the book distance field need to be updated as well

the solution for this problem needs to be very cheap, so we give the user a fixed list of places in kathmandu that they can select. then this information will also be stored in the book itself or collection, which then is shown in the book cards everywhere plus in places where it matters as the user needs to know the book they are buying it from the general location only. as we donot want to lose people to disintermidiation if we show then the full location of them. Also how can we handle if the sellers change their location from settings ? do we update all their book and collection? also what is the best way to find the shortest path between any two location from our fixed list? so that the book can have like only 4 km away or 11 km away, these factors are important for multitude of reasons, what if a use tires our self pay route then they at the end discover the place where they have to go is 11 km aways that won't be nice right, that is the reason for this feature I hope you understand
