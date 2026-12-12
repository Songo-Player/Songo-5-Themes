extends MarginContainer
var modulate_targets = []
	
func setup_album_record(record):
	if $AlbumButtonContainer.visible == false: $AlbumButtonContainer.show()
	%AlbumName.text = record.name
	%ArtistName.text = record.album_artist
	%AlbumFallbackCover.show()
	%AlbumCover.hide()
	if Artwork.album_image_path(record.asset_id) != "":
		var loader = AsyncImageLoader.load_async(Artwork.album_image_path(record.asset_id))
		loader.image_loaded.connect(func(texture):
			%AlbumCover.texture = texture
			%AlbumCover.show()
		)
