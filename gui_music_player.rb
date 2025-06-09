require 'rubygems'
require 'gosu'
# ==================================== CONSTANTS FOR UI ====================================================================================================================================================

TOP_COLOR = Gosu::Color.new(0xFF3C3C3C)    
BOTTOM_COLOR = Gosu::Color::BLACK

ALBUM_WIDTH = 220
ALBUM_HEIGHT = 220

COLUMNS = 2
ROWS = 2
ALBUMS_PER_PAGE = COLUMNS * ROWS


MAIN_AREA_WIDTH = 600
MENU_WIDTH = 250
TOTAL_WIDTH = MAIN_AREA_WIDTH + MENU_WIDTH

# ============================ ENUMERATION MODULES =================================================================================================================================================================================

module ZOrder
	BACKGROUND, PLAYER, UI = *0..2
end

module ScreenDisplay
	ALBUMS, TRACKS, PLAYLIST_TRACKS = *0..2
end

module MenuOption
  ALL_ALBUMS, PLAYLISTS, SORT_BY_YEAR = *0..2
end

module SortOption
  LATEST_TO_OLDEST, OLDEST_TO_LATEST = *0..1
end

# =========================== ALBUM + TRACK + PLAYLIST CLASS DEFINITIONS  ===================================================================================================================================================================================
# Put your record definitions here
class Album
  attr_accessor :title, :artist, :image, :tracks, :year
  def initialize(title, artist, image, tracks, year)
    @title = title
    @artist = artist
    @image = image
    @tracks = tracks
    @year = year
  end
end

class Track
	attr_accessor :name, :location
	def initialize (name, location)
		@name = name
		@location = location
	end
end

class Playlist
  attr_accessor :name, :tracks
  def initialize(name)
    @name = name
    @tracks = Array.new()
  end
  
  def add_track(track)
	if !@tracks.include?(track)
	  @tracks << track
	end
  end
  
  def remove_track(track)
    @tracks.delete(track)
  end
end

# ================================ READ DATA FROM ALBUMS.TXT ==============================================================================================================================================================================

def read_albums(filename)
	music_file = File.new(filename, "r")
	count = music_file.gets().to_i()
	albums = Array.new()
	i = 0
	while i < count
		album = read_album(music_file)
		albums << album
		i += 1
		end
		music_file.close()   
	return albums
end

def read_album(music_file)
	album_title = music_file.gets.chomp
	album_artist = music_file.gets.chomp
	album_image = music_file.gets.chomp
	album_year = music_file.gets.chomp.to_i 
	tracks = read_tracks(music_file)
	album = Album.new(album_title, album_artist, album_image, tracks, album_year)
	return album
end

def read_track(music_file)
	name = music_file.gets().chomp
	location = music_file.gets().chomp
	Track.new(name, location)
end

def read_tracks(music_file)
	count = music_file.gets().to_i()
	tracks = Array.new()
	i = 0
		while i < count
		track = read_track(music_file)
		tracks << track
		i += 1
		end
	return tracks
end

def read_images(albums)
	images = Array.new()
	i = 0
	while (i < albums.length)
		images << Gosu::Image.new("images/#{albums[i].image}")
		i += 1
	end
	return images
end

# ==================================================================================================================
# Reads in an array of albums from a file and then prints all the albums in the
# array to the terminal
def display_all_albums(albums)
  puts ("\n")
  puts ("----------------------------------------------")
  puts ("1. Display All Albums:")
  i = 0
  while (i < albums.length)
    print("[#{i + 1}] ")
    print_album(albums[i])
    puts()
    i += 1
  end
  puts ("----------------------------------------------")
end

def print_album(album)
    print ("Title: ")
    puts(album.title.to_s)
    print ("    Artist: ")
    puts(album.artist.to_s)
    print ("    Year: ")
    puts(album.year.to_s)
end

# ================================= MAIN WINDOW INITIALIZATION =================================================================================

class MusicPlayerMain < Gosu::Window

	def initialize
	    super TOTAL_WIDTH, 800
	    self.caption = "Music Player"
		
		#Fonts
    	@album_font = Gosu::Font.new(50, bold: true)
		@description_font = Gosu::Font.new(20, bold: true)
		@small_font = Gosu::Font.new(16)
		@info_font = Gosu::Font.new(20)
		@menu_font = Gosu::Font.new(18, bold: true)


		@text = Gosu::Color::WHITE
		@ScreenDisplay = 0
		@selected_track = 0
		@selected_album = 0
		@volume = 1.0
  		@current_track = nil
  		@song = nil
		@selected_menu_option = MenuOption::ALL_ALBUMS
		@sort_album_by_year = false
		@show_sort_options = false
		@selected_sort_option = SortOption::LATEST_TO_OLDEST

		# Put in your code here to load albums and tracks
		@albums = read_albums('albums.txt')
		@original_albums = @albums.dup
		@images = read_images(@albums)
		display_all_albums(@albums)

		@playlists = Array.new()
		@playlists << Playlist.new("Favorites")
		@playlists << Playlist.new("Recently Played")
		@playlists << Playlist.new("My Playlist")
		@selected_playlist = 0

		@current_page = 0
  		@total_pages = 0
		@total_pages = (@albums.length.to_f / ALBUMS_PER_PAGE).ceil

		@stop_button = Gosu::Image.new("buttons/stop.png")
		@play_button = Gosu::Image.new("buttons/play.png")
		@next_button = Gosu::Image.new("buttons/next.png")
		@previous_button = Gosu::Image.new("buttons/previous.png")
	end

# ==================================================================================================================
# !!!!!!!!!!!!!!!!!!!!!!! ALBUMS !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
# ==================================================================================================================
	
# ==================================================================================================================
def current_page_albums
	case @current_page
	when 0 then @albums[0..3]
	when 1 then @albums[4..7]
	when 2 then @albums[8..11]
	end
end

# ==================================================================================================================
# Draws the artwork on the screen for all the albums
def draw_albums
	y_position = 730

	@album_font.draw("Your Music Library", 104, 60, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
	@info_font.draw("Page #{@current_page + 1} of #{@total_pages}", 300 - (@info_font.text_width("Page #{@current_page + 1} of #{@total_pages}") / 2), y_position, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
	
	# Previous and next page buttons
	if @current_page > 0
		@description_font.draw("← Previous Page", 20, y_position, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
		@small_font.draw("(Left Arrow ← )", 20, y_position + 25, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
	end
	
	if @current_page < @total_pages - 1
		@description_font.draw("Next Page →", 520 - @description_font.text_width("Next Page →"), y_position, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
		@small_font.draw("(Right Arrow)", 520 - @small_font.text_width("(Right Arrow →)"), y_position + 25, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
	end
	
	current_albums = current_page_albums()

	albums_display_row = 0
	i = 0
	while albums_display_row < 2 && i < current_albums.length
		albums_display_column = 0
		while albums_display_column < 2 && i < current_albums.length
			album = current_albums[i]
			
			album_x_position = (albums_display_column * 250) + 70
			album_y_position = (albums_display_row * 280) + 150

			text_x_position = (albums_display_column * 250) + 182
			text_y_position = (albums_display_row * 280) + 380

			if area_clicked(album_x_position, album_y_position, album_x_position + 210, text_y_position + 25 + @small_font.height)
				@text = Gosu::Color.rgb(56, 161, 62)
			else
				@text = Gosu::Color::WHITE
			end

			global_album_index = @original_albums.index(album)
			if global_album_index && @images[global_album_index]
				image = @images[global_album_index]
				scale_x = ALBUM_WIDTH.to_f / image.width
				scale_y = ALBUM_HEIGHT.to_f / image.height
				image.draw(album_x_position, album_y_position, ZOrder::UI, scale_x, scale_y)
			end
			
			@description_font.draw(album.title, text_x_position - (@description_font.text_width(album.title) / 2), text_y_position, ZOrder::UI, 1.0, 1.0, @text)
			@small_font.draw(album.year, text_x_position - (@small_font.text_width(album.year) / 2), text_y_position + 25, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
			
			albums_display_column += 1
			i += 1
		end
		albums_display_row += 1
	end
	
	# show number of album for each page
	start_album = (@current_page * ALBUMS_PER_PAGE) + 1
	end_album = [@current_page * ALBUMS_PER_PAGE + current_albums.length, @albums.length].min
	@small_font.draw("Albums #{start_album}-#{end_album}", 300 - (@small_font.text_width("Albums #{start_album}-#{end_album}") / 2), y_position + 20, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
end

# ==================================================================================================================
def select_album(mouse_x, mouse_y)
	
	if mouse_x >= MAIN_AREA_WIDTH
		return select_menu(mouse_x, mouse_y)
	end

    album_row = 0
	i = 0
    while (album_row < 2) && i < current_page_albums.length
      album_column = 0
      while (album_column < 2) && i < current_page_albums.length
        album_x_position = (album_column * 250) + 70
        album_y_position = (album_row * 280) + 150

        text_y_position = (album_row * 280) + 380

		if area_clicked(album_x_position, album_y_position, album_x_position + 210, text_y_position + 50)
			@selected_album = @original_albums.index(current_page_albums[i])
			@ScreenDisplay = ScreenDisplay::TRACKS
			return
		end

		if mouse_x >= 520 - @description_font.text_width("Next Page →") && mouse_x <= (520 - @description_font.text_width("Next Page →")) + @description_font.text_width("Next Page →") &&
			mouse_y >= 730 && mouse_y <= 730 + @description_font.height && @current_page < @total_pages - 1
			@current_page += 1
			 return
		 end

		 if mouse_x >= 20 && mouse_x <= 20 + @description_font.text_width("← Previous Page") &&
			mouse_y >= 730 && mouse_y <= 730 + @description_font.height && @current_page > 0
			@current_page -= 1
			 return
		 end
  
        album_column += 1
		i += 1
      end
      album_row += 1
    end
end


# ==================================================================================================================
# !!!!!!!!!!!!!!!!!!!!!!! TRACKS !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
# ==================================================================================================================
#This goes from the main album page to the selected album page to let user choose what track they want to play

def draw_tracks(album)
	album_x_position = 108
	album_y_position = 80
	text_y_position = 530

    # Album image in the top center of the page
	album_index = @original_albums.index(album)
	if album_index && @images[album_index]
		image = @images[album_index]
		scale_x = (ALBUM_WIDTH.to_f / image.width)*1.7
		scale_y = (ALBUM_HEIGHT.to_f / image.height)*1.7
		image.draw(album_x_position, album_y_position, ZOrder::UI, scale_x, scale_y)
	end
	
	# draw title + artist
	@album_font.draw(album.title, album_x_position, text_y_position, ZOrder::UI, 0.7, 0.7, Gosu::Color::WHITE)
	@description_font.draw("#{album.artist} (#{album.year})", album_x_position, text_y_position + 35, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)

	# back to albums at the top left of the screen
	@description_font.draw("← Back to Albums", 20, 20, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)

	#draw previous and next buttons for tracks
	@previous_button.draw(200 - @previous_button.width, 480, ZOrder::UI, 1.0, 1.0)
	@next_button.draw(400, 480, ZOrder::UI, 1.0, 1.0)

	#draw play and stop buttons
	if @song
		if @song.playing?
			@stop_button.draw(275, 480, ZOrder::UI, 0.15, 0.15)
		else
			@play_button.draw(276, 480, ZOrder::UI, 1.0, 1.0)
		end
	end

	if !@song
		@play_button.draw(276, 480, ZOrder::UI, 1.0, 1.0)
	end

	# Draw tracks
	i = 0
	while i < album.tracks.length
		track = album.tracks[i]
		track_y_position = (i * 45) + 600

		# selected track (normal: white, hover: blue, clicked: green)
		if i == @selected_track
			@text = Gosu::Color.rgb(56, 161, 62)
		elsif area_clicked(album_x_position, track_y_position, album_x_position + @description_font.text_width("[#{i + 1}] " + track.name), track_y_position + @description_font.height)
			@text = Gosu::Color::BLUE  # when hover the track the text turn blue
		else
			@text = Gosu::Color::WHITE
		end

        # print the tracks name
		@description_font.draw("[#{i + 1}] " + track.name, album_x_position, track_y_position, ZOrder::UI, 1.0, 1.0, @text)
		
		# Add tracks to playlists
		plus_x_position = album_x_position + @description_font.text_width("[#{i + 1}] " + track.name) + 10
		@small_font.draw("[+]", plus_x_position, track_y_position, ZOrder::UI, 1.0, 1.0, Gosu::Color.rgb(56, 161, 62))
		
		i += 1
	end

	# Show now playing track
	if @current_track
		@info_font.draw("Now Playing: #{@current_track.name}", (MAIN_AREA_WIDTH - @info_font.text_width("Now Playing: #{@current_track.name}")) / 2, 460, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
	end
end

# ==================================================================================================================
def select_track(mouse_x, mouse_y)
	
	if mouse_x >= MAIN_AREA_WIDTH
		return select_menu(mouse_x, mouse_y)
	end

	album = @albums[@selected_album]
	album_x_position = 108
	
	# when user click back to album --> go back to the main album page
	if mouse_x >= 20 && mouse_x <= 20 + @description_font.text_width("← Back to Albums") &&
	   mouse_y >= 20 && mouse_y <= 20 + @description_font.height
		@ScreenDisplay = ScreenDisplay::ALBUMS
		return
	end

	# when user hit previous button --> go to previous track, if already at the 1 track then nothing happend
	if mouse_x >= 200 - @previous_button.width && mouse_x <= (200 - @previous_button.width) + @previous_button.width &&
		mouse_y >= 480 && mouse_y <= 480 + @previous_button.height
		if @selected_track > 0
		  @selected_track -= 1
		  playTrack(@selected_track, album)
		  puts("Previous track: #{album.tracks[@selected_track].name}")
		else
		  puts("Already at first track")
		end
	   return true
	 end

	 # when user hit next button --> go to next track, if already at the last track then nothing happend
	 if mouse_x >= 400 && mouse_x <= 400 + @next_button.width &&
		mouse_y >= 480 && mouse_y <= 480 + @next_button.height
		if @selected_track < album.tracks.length - 1
		  @selected_track += 1
		  playTrack(@selected_track, album)
		  puts("Next track: #{album.tracks[@selected_track].name}")
		else
		  puts("Already at last track")
		end
	   return true
	 end

	 # when user hit play button --> when the song is playing then pause
	if mouse_x >= 275 && mouse_x <= 275 + @play_button.width &&
		mouse_y >= 480 && mouse_y <= 480 + @play_button.height
	 	if @song
			if @song.playing?
				@song.pause
			else
				@song.play
			end
		end
	end

	# select track
	i = 0
	while i < album.tracks.length
		track = album.tracks[i]
		track_y_position = (i * 45) + 600
		
		# Check for track selection
		if mouse_x >= album_x_position && mouse_x <= album_x_position + @description_font.text_width("[#{i + 1}] " + track.name) &&
		   mouse_y >= track_y_position && mouse_y <= track_y_position + @description_font.height
			@selected_track = i
			playTrack(i, album)
			return  
		end
		
		# when user click add to playlist button
		plus_x_position = album_x_position + @description_font.text_width("[#{i + 1}] " + track.name) + 10
		if mouse_x >= plus_x_position && mouse_x <= plus_x_position + @small_font.text_width("[+]") &&
		   mouse_y >= track_y_position && mouse_y <= track_y_position + @description_font.height
			add_track_to_playlist(track)
			return
		end
		i += 1
	end
end

# ==================================================================================================================
# !!!!!!!!!!!!!!!!!!!!!!! MENU !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
# ==================================================================================================================

def draw_menu
  
# Draw menu
  Gosu.draw_quad(
    MAIN_AREA_WIDTH, 0, Gosu::Color.new(0xFF2A2A2A),
    TOTAL_WIDTH, 0, Gosu::Color.new(0xFF2A2A2A),
    TOTAL_WIDTH, 800, Gosu::Color.new(0xFF1A1A1A),
    MAIN_AREA_WIDTH, 800, Gosu::Color.new(0xFF1A1A1A),
    ZOrder::BACKGROUND
  )
  
  # draw line to sepereate menu option
  Gosu.draw_line(MAIN_AREA_WIDTH, 0, Gosu::Color::GRAY, MAIN_AREA_WIDTH, 800, Gosu::Color::GRAY, ZOrder::UI)
  Gosu.draw_line(MAIN_AREA_WIDTH, 150, Gosu::Color::GRAY, 850, 150, Gosu::Color::GRAY, ZOrder::UI)
  Gosu.draw_line(MAIN_AREA_WIDTH, 200, Gosu::Color::GRAY, 850, 200, Gosu::Color::GRAY, ZOrder::UI)
  Gosu.draw_line(MAIN_AREA_WIDTH, 250, Gosu::Color::GRAY, 850, 250, Gosu::Color::GRAY, ZOrder::UI)
  Gosu.draw_line(MAIN_AREA_WIDTH, 300, Gosu::Color::GRAY, 850, 300, Gosu::Color::GRAY, ZOrder::UI)
  
  @album_font.draw("Menu", MAIN_AREA_WIDTH + 70, 60, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
  
  # Options
  menu_options = ["All Albums", "Playlists", "Sort by Year"]
  
  text_y_position = 170
  text_x_position = MAIN_AREA_WIDTH + 20
  i = 0
  while i < menu_options.length
  
	color = nil
	if @selected_menu_option == i
		color = Gosu::Color.rgb(56, 161, 62)
	else
		color = Gosu::Color::WHITE
	end
  
	@menu_font.draw(menu_options[i], MAIN_AREA_WIDTH + 20, text_y_position + (i * 50), ZOrder::UI, 1.0, 1.0, color)
  
	i += 1
  end
  
  
  # when select playlist option
  if @selected_menu_option == MenuOption::PLAYLISTS
    draw_playlist_section(MAIN_AREA_WIDTH, text_y_position + 140)
  end
  
  # when select year sorting option
  if @selected_menu_option == MenuOption::SORT_BY_YEAR
    draw_year_sorting_section(MAIN_AREA_WIDTH, text_y_position + 140)
  end
end

# ==================================================================================================================

def select_menu(mouse_x, mouse_y)
	
	text_y_position = 170
	text_x_position = MAIN_AREA_WIDTH + 20
	i = 0
	while i < 3
	  option_y_position = text_y_position + (i * 50)
	  if mouse_x >= text_x_position && MAIN_AREA_WIDTH <= MAIN_AREA_WIDTH + MENU_WIDTH - 20 &&
		 mouse_y >= option_y_position && mouse_y <= option_y_position + 30
		@selected_menu_option = i
  
		# sort year option
		if i == MenuOption::SORT_BY_YEAR
		  @show_sort_options = !@show_sort_options
		else
		  @show_sort_options = false
		end
		return
	  end
	  i += 1
	end
	
	# when select sort option (options for sorts)
	if @selected_menu_option == MenuOption::SORT_BY_YEAR && @show_sort_options
	  sort_y_position = 370
	  
	  # Latest to oldest
	  if mouse_x >= MAIN_AREA_WIDTH + 30 && mouse_x <= MAIN_AREA_WIDTH + MENU_WIDTH - 20 &&
		 mouse_y >= sort_y_position && mouse_y <= sort_y_position + 25
		@selected_sort_option = SortOption::LATEST_TO_OLDEST
		sort_albums_by_year(@selected_sort_option)
		return
	  end
	  
	  # Oldest to latest 
	  if mouse_x >= MAIN_AREA_WIDTH + 30 && mouse_x <= MAIN_AREA_WIDTH + MENU_WIDTH - 20 &&
		 mouse_y >= sort_y_position + 30 && mouse_y <= sort_y_position + 55
		@selected_sort_option = SortOption::OLDEST_TO_LATEST
		sort_albums_by_year(@selected_sort_option)
		return
	  end
	  
	  # original order 
	  if mouse_x >= MAIN_AREA_WIDTH + 30 && mouse_x <= MAIN_AREA_WIDTH + MENU_WIDTH - 20 &&
		 mouse_y >= 412 && mouse_y <= 412 + 155
		reset_to_original_order()
		return
	  end
	end
	
	# when select playlists option (options for playlists)
	if @selected_menu_option == MenuOption::PLAYLISTS
		playlist_y_position = 370

		i = 0
		while i < @playlists.length
		  playlist = @playlists[i]
		  playlist_y = playlist_y_position + (i * 30)
	  
		  if mouse_x >= MAIN_AREA_WIDTH + 30 && mouse_x <= MAIN_AREA_WIDTH + MENU_WIDTH - 20 &&
			 mouse_y >= playlist_y && mouse_y <= playlist_y + 25
			@selected_playlist = i
			@ScreenDisplay = ScreenDisplay::PLAYLIST_TRACKS  
			break
		  end
		  i += 1
		end
	end
end
    

# ==================================================================================================================
# !!!!!!!!!!!!!!!!!!!!!!! PLAYLIST !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
# ==================================================================================================================

def draw_playlist_section(x, y_position_playlist)
  @description_font.draw("Your Playlists:", MAIN_AREA_WIDTH + 30, 340, ZOrder::UI, 1.0, 1.0, Gosu::Color::rgb(230, 240, 245))
  
 #Draw box for playlists options
  Gosu.draw_quad(
    MAIN_AREA_WIDTH + 10, 320, Gosu::Color::GRAY,
    TOTAL_WIDTH - 10, 320, Gosu::Color::GRAY,
    TOTAL_WIDTH - 10, 470, Gosu::Color::GRAY,
    MAIN_AREA_WIDTH + 10, 470, Gosu::Color::GRAY,
    ZOrder::BACKGROUND
  )

  Gosu.draw_quad(
    MAIN_AREA_WIDTH + 15, 325, Gosu::Color::BLACK,
    TOTAL_WIDTH - 15, 325, Gosu::Color::BLACK,
    TOTAL_WIDTH - 15, 465, Gosu::Color::BLACK,
    MAIN_AREA_WIDTH + 15, 465, Gosu::Color::BLACK,
    ZOrder::BACKGROUND
  )

  i = 0
  while i < @playlists.length
	playlist = @playlists[i]
	y_position_playlist = 370 + (i * 30)
  
	if i == @selected_playlist
	  color = Gosu::Color.rgb(56, 161, 62)
	else
	  color = Gosu::Color::WHITE
	end
  
	@small_font.draw("[#{i + 1}] #{playlist.name} (#{playlist.tracks.length} tracks)", MAIN_AREA_WIDTH + 30, y_position_playlist, ZOrder::UI, 1.0, 1.0, color)
  
	i += 1
  end

end

# ==================================================================================================================
def draw_playlist_tracks(playlist)
	# Draw playlist header
	@album_font.draw(playlist.name, 108, 80, ZOrder::UI, 0.8, 0.8, Gosu::Color::WHITE)
	
	# Show track count
	track_count = "#{playlist.tracks.length} tracks"
	@description_font.draw(track_count, 108, 130, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
	
	# Back to albums button
	@description_font.draw("← Back to Albums", 20, 20, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
	
	# Media controls
	@previous_button.draw(200 - @previous_button.width, 480, ZOrder::UI, 1.0, 1.0)
	@next_button.draw(400, 480, ZOrder::UI, 1.0, 1.0)
  
	if @song
	  if @song.playing?
		@stop_button.draw(275, 480, ZOrder::UI, 0.15, 0.15)
	  else
		@play_button.draw(276, 480, ZOrder::UI, 1.0, 1.0)
	  end
	else
	  @play_button.draw(276, 480, ZOrder::UI, 1.0, 1.0)
	end
	
	# Show now playing track
	if @current_track
	  @info_font.draw("Now Playing: #{@current_track.name}", (MAIN_AREA_WIDTH - @info_font.text_width("Now Playing: #{@current_track.name}")) / 2, 460, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
	end
	
	# Draw tracks
	i = 0
	while i < playlist.tracks.length
	  track = playlist.tracks[i]
	  track_y_position = (i * 45) + 180
	  
	  # Highlight selected track
	  if i == @selected_track
		@text = Gosu::Color.rgb(56, 161, 62)
	  elsif area_clicked(108, track_y_position, 108 + @description_font.text_width("[#{i + 1}] " + track.name), track_y_position + @description_font.height)
		@text = Gosu::Color::BLUE
	  else
		@text = Gosu::Color::WHITE
	  end
	  
	  # Draw track name
	  @description_font.draw("[#{i + 1}] " + track.name, 108, track_y_position, ZOrder::UI, 1.0, 1.0, @text)
	  
	  # Add remove button for playlist tracks
	  minus_x = 108 + @description_font.text_width("[#{i + 1}] " + track.name) + 10
	  @small_font.draw("[-]", minus_x, track_y_position + 2, ZOrder::UI, 1.0, 1.0, Gosu::Color.rgb(255, 100, 100))
	  
	  i += 1
	end
	
	# Show empty playlist message if no tracks
	if playlist.tracks.length == 0
	  @description_font.draw("This playlist is empty.", 108, 200, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
	  @small_font.draw("Add tracks from albums using the [+] button", 108, 230, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
	end
  end

  # ==================================================================================================================
def add_track_to_playlist(track)
	# Add to the currently selected playlist
	if @selected_playlist < @playlists.length
	  @playlists[@selected_playlist].add_track(track)
	  puts("Added '#{track.name}' to playlist '#{@playlists[@selected_playlist].name}'")
	end
  end
# ==================================================================================================================

def select_playlist_track(mouse_x, mouse_y)
	# Check if click is in the menu area
	if mouse_x >= MAIN_AREA_WIDTH
	  return select_menu(mouse_x, mouse_y)
	end
  
	playlist = @playlists[@selected_playlist]
	
	# Check back to albums button
	if mouse_x >= 20 && mouse_x <= 20 + @description_font.text_width("← Back to Albums") &&
	   mouse_y >= 20 && mouse_y <= 20 + @description_font.height
	  @ScreenDisplay = ScreenDisplay::ALBUMS
	  return
	end
	
	# Check media control buttons
	if mouse_x >= 200 - @previous_button.width && mouse_x <= (200 - @previous_button.width) + @previous_button.width &&
	   mouse_y >= 480 && mouse_y <= 480 + @previous_button.height
	  if @selected_track > 0
		@selected_track -= 1
		play_playlist_track(@selected_track, playlist)
		puts("Previous track: #{playlist.tracks[@selected_track].name}")
	  else
		puts("Already at first track")
	  end
	  return
	end
  
	if mouse_x >= 400 && mouse_x <= 400 + @next_button.width &&
	   mouse_y >= 480 && mouse_y <= 480 + @next_button.height
	  if @selected_track < playlist.tracks.length - 1
		@selected_track += 1
		play_playlist_track(@selected_track, playlist)
		puts("Next track: #{playlist.tracks[@selected_track].name}")
	  else
		puts("Already at last track")
	  end
	  return
	end
  
	if mouse_x >= 275 && mouse_x <= 275 + @play_button.width &&
	   mouse_y >= 480 && mouse_y <= 480 + @play_button.height
	  if @song
		if @song.playing?
		  @song.pause
		else
		  @song.play
		end
	  end
	  return
	end

	  # Check track clicks
	  playlist.tracks.each_with_index do |track, i|
		track_y_position = (i * 45) + 180
		track_width = @description_font.text_width("[#{i + 1}] " + track.name)
		
		# Check for track selection
		if mouse_x >= 108 && mouse_x <= 108 + track_width &&
		   mouse_y >= track_y_position && mouse_y <= track_y_position + @description_font.height
		  @selected_track = i
		  play_playlist_track(i, playlist)
		  return
		end
		
		# Check for remove button
		minus_x = 108 + track_width + 10
		minus_width = @small_font.text_width("[-]")
		if mouse_x >= minus_x && mouse_x <= minus_x + minus_width &&
		   mouse_y >= track_y_position && mouse_y <= track_y_position + @description_font.height
		  remove_track_from_playlist(track, playlist)
		  return
		end
	  end
	end
	# ==================================================================================================================

def play_playlist_track(i, playlist)
  if @song
    @song.stop
  end
  
  track = playlist.tracks[i]
  @current_track = track
  
  # Add to recently played playlist if it's not already there
  @playlists[1].add_track(track) if @playlists.length > 1 && !@playlists[1].tracks.include?(track)
  
  @song = Gosu::Song.new(track.location)
  @song.play(false)
  
  puts ("Now playing: #{track.name}")
end


def remove_track_from_playlist(track, playlist)
	playlist.remove_track(track)
	puts("Removed '#{track.name}' from playlist '#{playlist.name}'")
	
	# Adjust selected track if necessary
	if @selected_track >= playlist.tracks.length && playlist.tracks.length > 0
	  @selected_track = playlist.tracks.length - 1
	elsif playlist.tracks.length == 0
	  @selected_track = 0
	  if @song
		@song.stop
		@song = nil
		@current_track = nil
	  end
	end
  end
# ==================================================================================================================

def play_playlist_track(i, playlist)
	if @song
	  @song.stop
	end
	
	track = playlist.tracks[i]
	@current_track = track
	
	# Add to recently played playlist if it's not already there
	@playlists[1].add_track(track) if @playlists.length > 1 && !@playlists[1].tracks.include?(track)
	
	@song = Gosu::Song.new(track.location)
	@song.play(false)
	
	puts ("Now playing: #{track.name}")
  end

  # ==================================================================================================================  
  def remove_track_from_playlist(track, playlist)
	  playlist.remove_track(track)
	  puts("Removed '#{track.name}' from playlist '#{playlist.name}'")
	  
	  # Adjust selected track if necessary
	  if @selected_track >= playlist.tracks.length && playlist.tracks.length > 0
		@selected_track = playlist.tracks.length - 1
	  elsif playlist.tracks.length == 0
		@selected_track = 0
		if @song
		  @song.stop
		  @song = nil
		  @current_track = nil
		end
	  end
	end
# ==================================================================================================================
# !!!!!!!!!!!!!!!!!!!!!!! SORTING !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
# ==================================================================================================================

def sort_albums_by_year(sort_option)
	case sort_option
	when SortOption::LATEST_TO_OLDEST
	  @albums = @albums.sort_by { |album| -album.year }  # Negative for descending order
	when SortOption::OLDEST_TO_LATEST
	  @albums = @albums.sort_by { |album| album.year }   # Positive for ascending order
	end
	
	@total_pages = (@albums.length.to_f / ALBUMS_PER_PAGE).ceil
	@current_page = 0  # Reset to first page when sorting
	@sort_album_by_year = true
  end
  
# ==================================================================================================================
  def reset_to_original_order
	@albums = @original_albums.dup
	@total_pages = (@albums.length.to_f / ALBUMS_PER_PAGE).ceil
	@current_page = 0
	@sort_album_by_year = false
	@show_sort_options = false
  end
  
# ==================================================================================================================
def draw_year_sorting_section(menu_x, start_y)
	if @show_sort_options
	  # Show sort options title
	  @description_font.draw("Sort Options:", menu_x + 30, 340, ZOrder::UI, 1.0, 1.0, Gosu::Color::rgb(230, 240, 245))
  
	  sort_options = [
		"Latest to Oldest",
		"Oldest to Latest",
	  ]
  
	  i = 0
	  while i < sort_options.length
		y_pos = 370 + (i * 30)
		
		color = Gosu::Color::WHITE

		if i == @selected_sort_option
			color = Gosu::Color.rgb(56, 161, 62)
		else
			color = Gosu::Color::WHITE
		end
  
		@small_font.draw("[#{i + 1}] #{sort_options[i]}", menu_x + 30, y_pos, ZOrder::UI, 1.0, 1.0, color)
		i += 1
	  end
  
  
	  # Show reset option
	  	if mouse_x >= menu_x + 30 && mouse_x <= menu_x + MENU_WIDTH - 20 &&
			mouse_y >= 412 && mouse_y <= 412 + 155
			@small_font.draw("[3] Reset to Original Order", menu_x + 30, 430, ZOrder::UI, 1.0, 1.0, Gosu::Color.rgb(56, 161, 62))
			else
			@small_font.draw("[3] Reset to Original Order", menu_x + 30, 430, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
		end

		Gosu.draw_quad(
			menu_x + 10, 320, Gosu::Color::GRAY,
			TOTAL_WIDTH - 10, 320, Gosu::Color::GRAY,
			TOTAL_WIDTH - 10, 470, Gosu::Color::GRAY,
			menu_x + 10, 470, Gosu::Color::GRAY,
			ZOrder::BACKGROUND
		  )
		
		  Gosu.draw_quad(
			menu_x + 15, 325, Gosu::Color::BLACK,
			TOTAL_WIDTH - 15, 325, Gosu::Color::BLACK,
			TOTAL_WIDTH - 15, 465, Gosu::Color::BLACK,
			menu_x + 15, 465, Gosu::Color::BLACK,
			ZOrder::BACKGROUND
		  )
	end
end

# ==================================================================================================================
# !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
# ==================================================================================================================


# ==================================================================================================================
  # Detects if a 'mouse sensitive' area has been clicked on
  # i.e either an album or a track. returns true or false
  def area_clicked(leftX, topY, rightX, bottomY)
    (mouse_y >= topY) and (mouse_y <= bottomY) and (mouse_x >= leftX) and (mouse_x <= rightX)
  end

# ==================================================================================================================
  # Takes a track index and an album and plays the track from the album
  def playTrack(i, album)
    # Stop current song if one is playing
    if @song
      @song.stop
    end
    
    track = album.tracks[i]
    @current_track = track
    
    # Add to recently played playlist
    @playlists[1].add_track(track) if @playlists.length > 1
    
    # Load and play the new track
    @song = Gosu::Song.new(track.location)
    @song.play(false)
    
    puts ("Now playing: #{track.name}")
  end

# Draw a coloured background using TOP_COLOR and BOTTOM_COLOR
	def draw_background
        # Main area background
        Gosu.draw_quad(0, 0, TOP_COLOR, MAIN_AREA_WIDTH, 0, TOP_COLOR, MAIN_AREA_WIDTH, 800, BOTTOM_COLOR, 0, 800, BOTTOM_COLOR, ZOrder::BACKGROUND)
	end

 # Draws the album images and the track list for the selected album
 def draw
	draw_background()
	draw_menu()
  
	case @ScreenDisplay
	when ScreenDisplay::ALBUMS
	  draw_albums()
	when ScreenDisplay::TRACKS
	  draw_tracks(@albums[@selected_album])
	when ScreenDisplay::PLAYLIST_TRACKS
	  draw_playlist_tracks(@playlists[@selected_playlist])
	end
	
	# Debug info
	@info_font.draw("mouse_y: #{mouse_y}", 20, 760, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)		
  end
  

 	def needs_cursor? 
        true
    end

	# Handle mouse clicks
	def button_down(id)
		case id
		when Gosu::MsLeft
		  case @ScreenDisplay
		  when ScreenDisplay::ALBUMS
			select_album(mouse_x, mouse_y)
		  when ScreenDisplay::TRACKS
			select_track(mouse_x, mouse_y)
		  when ScreenDisplay::PLAYLIST_TRACKS
			select_playlist_track(mouse_x, mouse_y)
		  end
	when Gosu::KbLeft  # Left arrow for previous page
		if @ScreenDisplay == ScreenDisplay::ALBUMS && @current_page > 0
			@current_page -= 1
		end
	when Gosu::KbRight  # Right arrow for next page
		if @ScreenDisplay == ScreenDisplay::ALBUMS && @current_page < @total_pages - 1
			@current_page += 1
		end
	when Gosu::KbSpace  # Space to pause/resume
		if @song
			if @song.playing?
				@song.pause
			else
				@song.play
			end
		end
	when Gosu::KbEscape  # Escape to go back to albums from tracks
		if @ScreenDisplay == ScreenDisplay::TRACKS
			@ScreenDisplay = ScreenDisplay::ALBUMS
		end
	when Gosu::KbS  # S key to toggle sort by year
		@sort_album_by_year = !@sort_album_by_year
		@selected_menu_option = MenuOption::SORT_BY_YEAR
		sort_albums_by_year
	end
end
end

# Show is a method that loops through update and draw
MusicPlayerMain.new.show if __FILE__ == $0