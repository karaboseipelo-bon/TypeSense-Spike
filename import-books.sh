#!/bin/bash

# Wait for Typesense to be ready
# until curl -s http://typesense:8108/health | grep -q '"ok"'; do
#   echo "⏳ Waiting for Typesense to be ready..."
#   sleep 5
# done



# Confirm the collection has been created and only proceed if it exists
if curl -s -X GET "http://localhost:8108/collections/books" \
    -H "X-TYPESENSE-API-KEY: xyz" \
    -H "Content-Type: application/json" | grep -q '"name":"books"'; then

    echo "📚 Collection 'books' already exists. Skipping creation."
else
    echo "🏭 Creating collection 'books'..."
    curl -X POST "http://localhost:8108/collections" \
    -H "X-TYPESENSE-API-KEY: xyz" \
    -H "Content-Type: application/json" \
    -d '{
        "name": "books",
        "fields": [
            {
                "name": "title",
                "type": "string"
            },
            {
                "name": "authors",
                "type": "string[]",
                "facet": true
            },
            {
                "name": "publication_year",
                "type": "int32",
                "facet": true
            },
            {
                "name": "average_rating",
                "type": "float"
            },
            {
                "name": "image_url",
                "type": "string"
            },
            {
                "name": "ratings_count",
                "type": "int32"
            }
        ],
       "default_sorting_field": "ratings_count"
    }'
fi




if [ ! -f "books.jsonl" ]; then
  echo "❌ Error: books.jsonl file not found!"
  exit 1
fi


# Import the data
echo
echo "📥 Importing books from books.jsonl..."
curl -X POST "http://localhost:8108/collections/books/documents/import?action=create" \
  -H "X-TYPESENSE-API-KEY: xyz" \
  --data-binary @books.jsonl