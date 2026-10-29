class Movie < ApplicationRecord
  def self.all_ratings
    %w[G PG PG-13 R]
  end

  def self.with_ratings(ratings, sort_by)
    if ratings.nil?
      all.order sort_by
    else
      where(rating: ratings.map(&:upcase)).order sort_by
    end
  end




def self.find_in_tmdb(search_params)
  title = search_params[:title]
  release_year = search_params[:release_year]
  language = search_params[:language]

  query = {
    api_key: ENV.fetch('TMDB_API_KEY'),
    query: title
  }

  query[:year] = release_year if release_year.present?
  query[:language] = 'en-US' if language == 'en'

  response = Faraday.get(
    'https://api.themoviedb.org/3/search/movie',
    query
  )

  unless response.success?
    raise "TMDb API request failed: #{response.status}"
  end

  data = JSON.parse(response.body)

  data.fetch('results', []).filter_map do |movie|
    next if movie['title'].blank?

    release_date = begin
      Date.iso8601(movie['release_date'].to_s)
    rescue ArgumentError
      nil
    end
# Movies without a release date should still appear in results.
# Exclude only movies that are already saved.
existing_movies = Movie.where(title: movie['title'])

if release_date.nil?
  existing_movies = existing_movies.where(release_date: nil)
else
  existing_movies = existing_movies.where(
    release_date: release_date.all_day
  )
end

next if existing_movies.exists?



    Movie.new(
      title: movie['title'],
      release_date: release_date,
      description: movie['overview'],
      rating: 'R'
    )
  end
end


end
