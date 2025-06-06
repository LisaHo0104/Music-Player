require 'rubygems'
require 'gosu'
# ========================================================================================================================================================================================
TOP_COLOR = Gosu::Color.new(0xFF3C3C3C)    
BOTTOM_COLOR = Gosu::Color::BLACK

module ZOrder
  BACKGROUND, PLAYER, UI = *0..2
end

PADDING = 20
ALBUM_WIDTH = 220
ALBUM_HEIGHT = 220
COLUMNS = 2
ROWS = 2
ALBUMS_PER_PAGE = COLUMNS * ROWS

# ==============================================================================================================================================================================================================

module Genre
  POP, CLASSIC, JAZZ, ROCK, VARIOUS = *1..5
end

$genre_names = ['Null', 'Pop', 'Classic', 'Jazz', 'Rock', 'Various']

module ScreenDisplay
  ALBUMS, TRACKS = *0..1
end


# ==============================================================================================================================================================================================================
# Put your record definitions here
class Album
  attr_accessor :title, :artist, :image, :tracks
  def initialize(title, artist, image, tracks)
    @title = title
    @artist = artist
    @image = image
    @tracks = tracks
  end
end

class Track
	attr_accessor :name, :location
	def initialize (name, location)
		@name = name
		@location = location
	end
end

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
	tracks = read_tracks(music_file)
	album = Album.new(album_title, album_artist, album_image, tracks)
	return album
end

def read_track(music_file)
	title = music_file.gets().chomp
	location = music_file.gets().chomp
	Track.new(title, location)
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
end

# ==================================================================================================================
class MusicPlayerMain < Gosu::Window

	def initialize
	    super 600, 800
	    self.caption = "Music Player"
    	@album_font = Gosu::Font.new(50, bold: true)
		@description_font = Gosu::Font.new(20, bold: true)
		@small_font = Gosu::Font.new(16)
		@info_font = Gosu::Font.new(20)
		@text = Gosu::Color::WHITE
		@ScreenDisplay = 0
		@selected_track = 0
		@selected_album = 0
		@volume = 1.0
  		@current_track = nil
  		@song = nil

		# Put in your code here to load albums and tracks
		@albums = read_albums('albums.txt')
		@images = read_images(@albums)
		display_all_albums(@albums)

		@current_page = 0
  		@total_pages = 0
		@total_pages = (@albums.length.to_i / ALBUMS_PER_PAGE)

		@stop_button = Gosu::Image.new("buttons/stop.png")
		@play_button = Gosu::Image.new("buttons/play.png")
		@next_button = Gosu::Image.new("buttons/next.png")
		@previous_button = Gosu::Image.new("buttons/previous.png")


		
	end

# ==================================================================================================================
def current_page_albums
  case @current_page
  when 0 then @albums[0..3]
  when 1 then @albums[4..7]
  when 2 then @albums[8..11]
  else []
  end
end

# ==================================================================================================================
# Draws the artwork on the screen for all the albums
def draw_albums
	nav_y = 730
	@album_font.draw("Your Music Library", 104, 60, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
	
	# Page indicator
	page_info = "Page #{@current_page + 1} of #{@total_pages}"
	@info_font.draw(page_info, 300 - (@info_font.text_width(page_info) / 2), nav_y, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
	
	# Navigation buttons
	
	if @current_page > 0
		@description_font.draw("← Previous Page", 50, nav_y, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
		@small_font.draw("(Left Arrow ← )", 50, nav_y + 25, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
	end
	
	if @current_page < @total_pages - 1
		@description_font.draw("Next Page →", 550 - @description_font.text_width("Next Page →"), nav_y, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
		@small_font.draw("(Right Arrow)", 550 - @small_font.text_width("(Right Arrow →)"), nav_y + 25, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
	end
	
	current_page_albums = current_page_albums()

		albums_display_row = 0
		i = 0
		while albums_display_row < 2 && i < current_page_albums.length
			albums_display_column = 0
			while albums_display_column < 2  && i < current_page_albums.length
				album = current_page_albums[i]
				
				album_x_position = (albums_display_column * 250) + 70
				album_y_position = (albums_display_row * 280) + 150

				text_x_position = (albums_display_column * 250) + 182
				text_y_position = (albums_display_row * 280) + 380

				if area_clicked(album_x_position, album_y_position, album_x_position + 210, @description_font.height + text_y_position)
					@text = Gosu::Color.rgb(56, 161, 62)
				else
					@text = Gosu::Color::WHITE
				end

				global_album_index = (@current_page * ALBUMS_PER_PAGE) + i
				if @images[global_album_index]
					image = @images[global_album_index]
					scale_x = ALBUM_WIDTH.to_f / image.width
					scale_y = ALBUM_HEIGHT.to_f / image.height
					image.draw(album_x_position, album_y_position, ZOrder::UI, scale_x, scale_y)
				end
				@description_font.draw(album.title, text_x_position - (@description_font.text_width(album.title) / 2), text_y_position, ZOrder::UI, 1.0, 1.0, @text)
				
				albums_display_column += 1
				i += 1
			end
			albums_display_row += 1
		end
		# Show which albums are currently displayed
	start_album = (@current_page * ALBUMS_PER_PAGE) + 1
	end_album = [@current_page * ALBUMS_PER_PAGE + current_page_albums.length, @albums.length].min
	@small_font.draw("Showing albums #{start_album}-#{end_album}", 313 - (@info_font.text_width("Showing albums #{start_album}-#{end_album}") / 2), nav_y + 20, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)
  end

# ==================================================================================================================
def select_album(mouse_x, mouse_y)

    album_row = 0
	i = 0
    while (album_row < 2) && i < current_page_albums.length
      album_column = 0
      while (album_column < 2) && i < current_page_albums.length
        #i = (album_row * 2) + album_column
  
        album_x_position = (album_column * 250) + 70
        album_y_position = (album_row * 280) + 150
  
        text_y_position = (album_row * 280) + 380
  
		if area_clicked(album_x_position, album_y_position, album_x_position + 210, text_y_position + 50)
			# Calculate the global album index
			@selected_album = (@current_page * ALBUMS_PER_PAGE) + i
			@ScreenDisplay = ScreenDisplay::TRACKS
			puts("Selected album: #{@albums[@selected_album].title}")
			return
		end

		if mouse_x >= 550 - @description_font.text_width("Next Page →") && mouse_x <= (550 - @description_font.text_width("Next Page →")) + @description_font.text_width("Next Page →") &&
			mouse_y >= 730 && mouse_y <= 730 + @description_font.height
			@current_page += 1
			 return
		 end

		 if mouse_x >= 50 && mouse_x <= 50 + @description_font.text_width("← Previous Page") &&
			mouse_y >= 730 && mouse_y <= 730 + @description_font.height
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
def draw_tracks(album)
    # Draw the slected album
	album_x_position = 108
	album_y_position = 80

    # text position for album name
	text_y_position = 530

    # Album image
	image = @images[@selected_album]
	scale_x = (ALBUM_WIDTH.to_f / image.width)*1.7
	scale_y = (ALBUM_HEIGHT.to_f / image.height)*1.7
	image.draw(album_x_position, album_y_position, ZOrder::UI, scale_x, scale_y)
	@album_font.draw(album.title, album_x_position, text_y_position, ZOrder::UI, 0.7, 0.7, Gosu::Color::WHITE)

    # print artist name of the album
	artist = @albums[@selected_album].artist
	@description_font.draw(artist, album_x_position, text_y_position + 35, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)

	# back to albums at the top left of the screen
	@description_font.draw("← Back to Albums", 20, 20, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)

	@previous_button.draw(200 - @previous_button.width, 480, ZOrder::UI, 1.0, 1.0)
	@next_button.draw(400, 480, ZOrder::UI, 1.0, 1.0)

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

		# Highlight selected track
		if i == @selected_track
			@text = Gosu::Color.rgb(56, 161, 62)
		elsif area_clicked(album_x_position, track_y_position, album_x_position + @description_font.text_width("[#{i + 1}] " + track.name), track_y_position + @description_font.height)
			@text = Gosu::Color::BLUE  # when hoever the track the text turn blue
		else
			@text = Gosu::Color::WHITE
		end

        # print the tracks name
		@description_font.draw("[#{i + 1}] " + track.name, album_x_position, track_y_position, ZOrder::UI, 1.0, 1.0, @text)
		i += 1
	end

	# Show now playing track
	if @current_track
		@info_font.draw("Now Playing: #{@current_track.name}", (600 - @info_font.text_width("Now Playing: #{@current_track.name}") * 0.5) / 2, 460, ZOrder::UI, 0.5, 0.5, Gosu::Color::WHITE)
	end
end

# ==================================================================================================================
def select_track(mouse_x, mouse_y)
	album = @albums[@selected_album]
	album_x_position = 108
	
	# Check when the back to album to be click
	if mouse_x >= 20 && mouse_x <= 20 + @description_font.text_width("← Back to Albums") &&
	   mouse_y >= 20 && mouse_y <= 20 + @description_font.height
		@ScreenDisplay = ScreenDisplay::ALBUMS
		return
	end

	if mouse_x >= 200 - @previous_button.width && mouse_x <= (200 - @previous_button.width) + @previous_button.width &&
		mouse_y >= 480 && mouse_y <= 480 + @previous_button.height
		album = @albums[@selected_album]
		if @selected_track > 0
		  @selected_track -= 1
		  playTrack(@selected_track, album)
		  puts("Previous track: #{album.tracks[@selected_track].name}")
		else
		  puts("Already at first track")
		end
	   return true
	 end

	 if mouse_x >= 400 && mouse_x <= 400 + @next_button.width &&
		mouse_y >= 480 && mouse_y <= 480 + @next_button.height
		album = @albums[@selected_album]
		if @selected_track < album.tracks.length - 1
		  @selected_track += 1
		  playTrack(@selected_track, album)
		  puts("Next track: #{album.tracks[@selected_track].name}")
		else
		  puts("Already at last track")
		end
	   return true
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
	end


	# when the track is clicked
	i = 0
	while i < album.tracks.length
		track = album.tracks[i]
		track_y_position = (i * 45) + 600
		track_width = @description_font.text_width("[#{i + 1}] " + track.name)
		
		if mouse_x >= album_x_position && mouse_x <= album_x_position + track_width &&
		   mouse_y >= track_y_position && mouse_y <= track_y_position + @description_font.height
			@selected_track = i
			playTrack(i, album)
            # exit when the track is clicked
			return  
		end
		i += 1
	end
end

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
    
    # Load and play the new track
    @song = Gosu::Song.new(track.location)
    @song.play(false)
    
    puts ("Now playing: #{track.name}")
  end

# Draw a coloured background using TOP_COLOR and BOTTOM_COLOR
	def draw_background
        Gosu.draw_quad(0, 0, TOP_COLOR, 600, 0, TOP_COLOR, 600, 800, BOTTOM_COLOR, 0, 800, BOTTOM_COLOR, ZOrder::BACKGROUND)
	end

 # Draws the album images and the track list for the selected album
	def draw
		draw_background()

		case @ScreenDisplay
		when ScreenDisplay::ALBUMS
			draw_albums()
		when ScreenDisplay::TRACKS
			draw_tracks(@albums[@selected_album])
		end
		
		# Debug info (you can remove these lines if not needed)
		#@info_font.draw("mouse_x: #{mouse_x}", 20, 740, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)    
    	@info_font.draw("mouse_y: #{mouse_y}", 20, 760, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
		
	end

 	def needs_cursor?; 
        true; 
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
end
end
end

# Show is a method that loops through update and draw
MusicPlayerMain.new.show if __FILE__ == $0