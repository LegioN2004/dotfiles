mkdir -p cropped

for file in *.png; do
    magick "$file" -crop 1200x800+200+100 +repage "cropped/$file"
done

open cropped
