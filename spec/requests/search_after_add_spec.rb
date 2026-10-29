require 'rails_helper'
require 'nokogiri'

RSpec.describe 'Adding movies across searches', type: :request do
  it 'can add the remaining movie after adding the first' do
    results = {
      results: [
        {
          title: 'First Sample Film',
          release_date: '2000-09-15',
          overview: 'First film'
        },
        {
          title: 'Last Sample Film',
          release_date: '2000-10-01',
          overview: 'Last film'
        }
      ]
    }

    stub_request(:get, /api\.themoviedb\.org/)
      .to_return(status: 200, body: results.to_json)

    search_params = { title: 'Sample Film', language: 'all' }

    get search_tmdb_path, params: search_params
    rows = Nokogiri::HTML(response.body).css('#search_movies tbody tr')
    expect(rows.size).to eq(2)

    first_form = rows.first.at_css('form')
    first_params = first_form.css('input[type="hidden"]').to_h do |input|
      [input['name'], input['value']]
    end.slice('title', 'rating', 'release_date', 'description')

    post add_movie_path, params: first_params

    expect(Movie.exists?(title: 'First Sample Film')).to be(true)

    get search_tmdb_path, params: search_params
    rows = Nokogiri::HTML(response.body).css('#search_movies tbody tr')

    expect(rows.size).to eq(1)
    expect(rows.first.at_css('td').text.strip).to eq('Last Sample Film')

    last_form = rows.first.at_css('form')
    expect(last_form).not_to be_nil

    last_params = last_form.css('input[type="hidden"]').to_h do |input|
      [input['name'], input['value']]
    end.slice('title', 'rating', 'release_date', 'description')

    post add_movie_path, params: last_params

    expect(Movie.exists?(title: 'Last Sample Film')).to be(true)
  end
end
