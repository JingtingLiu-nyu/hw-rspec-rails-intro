
require 'rails_helper'
require 'spec_helper'

describe Movie do
  describe 'searching TMDb by keyword' do

    it 'returns movies from TMDb API' do
      fake_response = {
        results: [
          {
            title: 'Sydney 2000 Olympics Opening Ceremony',
            release_date: '2000-09-15',
            overview: 'Olympic opening ceremony'
          },
          {
            title: 'Sydney 2000 Olympics Closing Ceremony',
            release_date: '2000-10-01',
            overview: 'Olympic closing ceremony'
          }
        ]
      }

      stub_request(
        :get,
        %r{api\.themoviedb\.org/3/search/movie}
      ).to_return(
        status: 200,
        body: fake_response.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )

      movies = Movie.find_in_tmdb(
        title: 'Olympics',
        release_year: '2000',
        language: 'en'
      )

      expect(movies.length).to eq(2)
      expect(movies.first.title).to eq(
        'Sydney 2000 Olympics Opening Ceremony'
      )
      expect(movies.first.rating).to eq('R')
      expect(movies.first).not_to be_persisted
    end

    it 'excludes movies already saved in the database' do
      Movie.create!(
        title: 'Sydney 2000 Olympics Opening Ceremony',
        rating: 'R',
        release_date: Date.new(2000, 9, 15)
      )




      fake_response = {
        results: [
          {
            title: 'Sydney 2000 Olympics Opening Ceremony',
            release_date: '2000-09-15',
            overview: 'Opening ceremony'
          },
          {
            title: 'Sydney 2000 Olympics Closing Ceremony',
            release_date: '2000-10-01',
            overview: 'Closing ceremony'
          }
        ]
      }

      stub_request(
        :get,
        %r{api\.themoviedb\.org/3/search/movie}
      ).to_return(
        status: 200,
        body: fake_response.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )

      movies = Movie.find_in_tmdb(
        title: 'Olympics',
        release_year: '2000',
        language: 'en'
      )

      expect(movies.length).to eq(1)
      expect(movies.first.title).to eq(
        'Sydney 2000 Olympics Closing Ceremony'
      )
    end

  end
end
