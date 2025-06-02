require 'rubygems'
require 'gosu'
# ========================================================================================================================================================================================
TOP_COLOR = Gosu::Color.new(0xFF3C3C3C)    
BOTTOM_COLOR = Gosu::Color::BLACK

module ZOrder
  BACKGROUND, PLAYER, UI = *0..2
end

PADDING = 20
ALBUM_WIDTH = 280
ALBUM_HEIGHT = 320
COLUMNS = 3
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
		@credit_font = Gosu::Font.new(15)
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
		
	end

# ==================================================================================================================
# Draws the artwork on the screen for all the albums
def draw_albums
	@album_font.draw("Your Music Library", 104, 60, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
		albums_display_row = 0
		while albums_display_row < 2
			albums_display_column = 0
			while albums_display_column < 2
				i = (albums_display_row * 2) + albums_display_column
				album = @albums[i]
				album_x_position = (albums_display_column * 250) + 70
				album_y_position = (albums_display_row * 280) + 170

				text_x_position = (albums_display_column * 250) + 182
				text_y_position = (albums_display_row * 280) + 400

				if area_clicked(album_x_position, album_y_position, album_x_position + 210, @description_font.height + text_y_position)
					@text = Gosu::Color.rgb(56, 161, 62)
				else
					@text = Gosu::Color::WHITE
				end

				@images[i].draw(album_x_position, album_y_position, ZOrder::UI, scale_x = 0.7, scale_y = 0.7)
				@description_font.draw(album.title, text_x_position - (@description_font.text_width(album.title) / 2), text_y_position, ZOrder::UI, 1.0, 1.0, @text)
				
				albums_display_column += 1
			end
			albums_display_row += 1
		end
  end

# ==================================================================================================================
def select_album(mouse_x, mouse_y)
    album_row = 0
    while (album_row < 2)
      album_column = 0
      while (album_column < 2)
        i = (album_row * 2) + album_column
  
        album_x_position = (album_column * 250) + 70
        album_y_position = (album_row * 280) + 170
  
        text_y_position = (album_row * 280) + 400
  
        if area_clicked(album_x_position, album_y_position, album_x_position + 210, text_y_position + @description_font.height)
          @selected_album = i
          @ScreenDisplay = ScreenDisplay::TRACKS
        end
  
        album_column += 1
      end
      album_row += 1
    end
  end
# ==================================================================================================================
def draw_tracks(album)
    # Draw the slected album
	album_x_position = 108
	album_y_position = 50

    # text position for album name
	text_y_position = album_y_position + @images[@selected_album].height + 110

    # Album image
	@images[@selected_album].draw(album_x_position, album_y_position, ZOrder::UI, 1.3, 1.3)
	@album_font.draw(album.title, album_x_position, text_y_position, ZOrder::UI, 0.7, 0.7, Gosu::Color::WHITE)

    # print artist name of the album
	artist = @albums[@selected_album].artist
	@description_font.draw(artist, album_x_position, text_y_position + 35, ZOrder::UI, 1.0, 1.0, Gosu::Color::GRAY)

	# back to albums at the top left of the screen
	@description_font.draw("← Back to Albums", 20, 20, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)

	# Draw tracks
	i = 0
	while i < album.tracks.length
		track = album.tracks[i]
		track_y_position = (i * 45) + 530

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
		@info_font.draw("Now Playing: #{@current_track.name}", 110, 700, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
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
	
	# when the track is clicked
	i = 0
	while i < album.tracks.length
		track = album.tracks[i]
		track_y_position = (i * 45) + 530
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
    	#@info_font.draw("mouse_y: #{mouse_y}", 20, 760, ZOrder::UI, 1.0, 1.0, Gosu::Color::WHITE)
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
	end
end
end

# Show is a method that loops through update and draw
MusicPlayerMain.new.show if __FILE__ == $0