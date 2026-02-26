# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# require pour la methode faker
require 'faker'
# require pour l'API tmdb
require "json"
require "open-uri"


# 1. Clean the database 🗑️
puts "Cleaning database..."
Movie.destroy_all
# 2. Create the instances 🏗️
# Ajout en code dur avec des create
Movie.create(title: "Wonder Woman 1984", overview: "Wonder Woman comes into conflict with the Soviet Union during the Cold War in the 1980s", poster_url: "https://image.tmdb.org/t/p/original/8UlWHLMpgZm9bx6QYh0NFoq67TZ.jpg", rating: 6.9)
Movie.create(title: "The Shawshank Redemption", overview: "Framed in the 1940s for double murder, upstanding banker Andy Dufresne begins a new life at the Shawshank prison", poster_url: "https://image.tmdb.org/t/p/original/q6y0Go1tsGEsmtFryDOJo3dEmqu.jpg", rating: 8.7)
Movie.create(title: "Titanic", overview: "101-year-old Rose DeWitt Bukater tells the story of her life aboard the Titanic.", poster_url: "https://image.tmdb.org/t/p/original/9xjZS2rlVxm8SFx8kPC3aIGCOYQ.jpg", rating: 7.9)
Movie.create(title: "Ocean's Eight", overview: "Debbie Ocean, a criminal mastermind, gathers a crew of female thieves to pull off the heist of the century.", poster_url: "https://image.tmdb.org/t/p/original/MvYpKlpFukTivnlBhizGbkAe3v.jpg", rating: 7.0)
# Ajout à l'aide de la gem faker
Movie.create!(
  title: Faker::Movie.title,
  overview: Faker::Movie.quote,
  poster_url: "https://image.tmdb.org/t/p/original/MvYpKlpFukTivnlBhizGbkAe3v.jpg", # Faker n'a pas de poster URL de films réels
  rating: rand(1.0..10.0).round(1)
)
Movie.create!(
  title: Faker::Movie.title,
  overview: Faker::Movie.quote,
  poster_url: "https://fr.web.img5.acsta.net/r_1920_1080/img/c5/66/c5667dbe97de6fd118986affe085f643.jpg", # Faker n'a pas de poster URL de films réels
  rating: rand(1.0..10.0).round(1)
)
Movie.create!(
  title: "V for Vendetta",
  overview: Faker::Movies::VForVendetta.speech,
  poster_url: "https://fr.web.img2.acsta.net/c_310_420/medias/nmedia/18/36/31/71/18479867.jpg", # Faker n'a pas de poster URL de films réels
  rating: rand(1.0..10.0).round(1)
)

# Methode API TMDB
# 1 On définit l'URL de l'API (Remplace 'TON_API_KEY' par ta vraie clé)
api_key = ENV["TMDB_API_KEY"]
url = "https://api.themoviedb.org/3/movie/top_rated?api_key=#{api_key}&language=en-US&page=1"
puts "Fetching movies from TMDB..."
# 2 On ouvre l'URL et on lit le contenu
user_serialized = URI.open(url).read
# 3 On transforme le texte JSON en un Hash Ruby utilisable
data = JSON.parse(user_serialized)

# 4 On boucle sur les 3 premiers résultats
# data["results"].first(5).each do |movie_data|
#   puts "Creating #{movie_data["title"]}..."

#   Movie.create!(
#     title: movie_data["title"],
#     overview: movie_data["overview"],
#     poster_url: "https://image.tmdb.org/t/p/w500#{movie_data["poster_path"]}",
#     rating: movie_data["vote_average"]
#   )
# end
begin
  user_serialized = URI.open(url).read
  data = JSON.parse(user_serialized)

  data["results"].first(5).each do |movie_data|
    # On vérifie si le film existe déjà pour ne pas faire planter le seed
    movie = Movie.find_or_create_by!(title: movie_data["title"]) do |m|
      m.overview = movie_data["overview"]
      m.poster_url = "https://image.tmdb.org/t/p/w500#{movie_data["poster_path"]}"
      m.rating = movie_data["vote_average"]
    end
    puts "✅ Created or found: #{movie.title}"
  end
rescue => e
  puts "❌ Error fetching API: #{e.message}"
end
# 3. Display a message 🎉
puts "Finished! Created #{Movie.count} movies."
