require "sinatra"
require "json"

set :public_folder, "public"

before do
  content_type :html
end

helpers do
  def stats
    session[:total] ||= 0
    session[:hits] ||= 0
    session[:streak] ||= 0
  end
end

enable :sessions

get "/" do
  stats
  erb :index
end

post "/draw" do
  content_type :json

  stats

  denominator = params[:denominator].to_i

  if denominator < 1 || denominator > 10000
    status 400
    return { error: "確率を正しく設定してください" }.to_json
  end

  session[:total] += 1

  hit = rand(denominator) == 0

  if hit
    session[:hits] += 1
    session[:streak] = 0
  else
    session[:streak] += 1
  end

  {
    hit: hit,
    total: session[:total],
    hits: session[:hits],
    streak: session[:streak],
    rate: (session[:hits].to_f /
      session[:total] * 100).round(2)
  }.to_json
end

post "/reset" do
  session[:total] = 0
  session[:hits] = 0
  session[:streak] = 0

  { success: true }.to_json
end
