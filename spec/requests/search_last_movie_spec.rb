
require 'rails_helper'
require 'nokogiri'

RSpec.describe 'Adding the last TMDb search result', type: :request do
  it 'submits the last movie form and saves the correct movie' do
    fake_movies = [
      Movie.new(
        title: 'First Test Movie',
        rating: 'R',
        release_date: Date.new(2020, 1, 1),
        description: 'First movie'
      ),
      Movie.new(
        title: 'Last Test Movie',
        rating: 'R',
        release_date: Date.new(2021, 1, 1),
        description: 'Last movie'
      )
    ]

    allow(Movie).to receive(:find_in_tmdb).and_return(fake_movies)

    get search_tmdb_path, params: {
      title: 'Test',
      language: 'all'
    }

    expect(response).to have_http_status(:ok)

    html = Nokogiri::HTML(response.body)
    rows = html.css('#search_movies tbody tr')

    expect(rows.length).to eq(2)

    last_form = rows.last.at_css('form')
    expect(last_form).not_to be_nil
    expect(last_form.at_css('input[type="submit"]')).not_to be_nil

    movie_params = {}
    last_form.css('input[type="hidden"]').each do |input|
      if %w[title rating release_date description].include?(input['name'])
        movie_params[input['name']] = input['value']
      end
    end

    expect {
      post add_movie_path, params: movie_params
    }.to change(Movie, :count).by(1)

    expect(Movie.order(:id).last.title).to eq('Last Test Movie')
  end
end
