
require 'rails_helper'

describe MoviesController, type: :controller do
  describe 'searching TMDb' do
    before :each do
      @fake_results = [
        double('movie1'),
        double('movie2')
      ]

      @search_params = {
        title: 'hardware',
        release_year: '1990',
        language: 'en'
      }

      @request_params = @search_params.merge(commit: 'Search')
    end

    it 'calls the model method that performs TMDb search' do
      expect(Movie).to receive(:find_in_tmdb).
        with(@search_params).
        and_return(@fake_results)

      get :search_tmdb, params: @request_params
    end

    it 'selects the Search Results template for rendering' do
      allow(Movie).to receive(:find_in_tmdb).
        and_return(@fake_results)

      get :search_tmdb, params: @request_params

      expect(response).to render_template('search_tmdb')
    end

    it 'makes the TMDb search results available to that template' do
      allow(Movie).to receive(:find_in_tmdb).
        and_return(@fake_results)

      get :search_tmdb, params: @request_params

      expect(assigns(:movies)).to eq(@fake_results)
    end

    it 'shows an error when title is missing' do
      get :search_tmdb, params: {
        title: '',
        release_year: '2000',
        language: 'en',
        commit: 'Search'
      }

      expect(flash.now[:warning]).
        to eq('Please fill in all required fields!')
    end

    it 'shows an error when no movies are found' do
      allow(Movie).to receive(:find_in_tmdb).and_return([])

      get :search_tmdb, params: @request_params

      expect(flash.now[:warning]).
        to eq('No movies found with given parameters!')
    end

    it 'does not search when opening the page initially' do
      expect(Movie).not_to receive(:find_in_tmdb)

      get :search_tmdb

      expect(assigns(:movies)).to eq([])
    end
  end

it 'searches when title is provided without commit parameter' do
  allow(Movie).to receive(:find_in_tmdb).and_return(@fake_results)

  get :search_tmdb, params: {
    title: 'hardware',
    release_year: '',
    language: 'all'
  }

  expect(assigns(:movies)).to eq(@fake_results)
end


describe 'adding a movie from TMDb' do
  let(:movie_params) do
    {
      title: 'Test Movie',
      rating: 'R',
      release_date: '2020-01-01',
      description: 'A test movie'
    }
  end

  it 'saves the movie to the database' do
    expect {
      post :add_movie, params: movie_params
    }.to change(Movie, :count).by(1)

    movie = Movie.last
    expect(movie.title).to eq('Test Movie')
    expect(movie.rating).to eq('R')
  end

  it 'redirects to search with a success message' do
    post :add_movie, params: movie_params

    expect(response).to redirect_to(search_tmdb_path)
    expect(flash[:success]).to eq(
      'Test Movie was successfully added to RottenPotatoes.'
    )
  end
end

end
