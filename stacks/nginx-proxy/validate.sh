# SCRIPT_DIR=$(dirname "$0")

# echo "SCRIPT_DIR = $SCRIPT_DIR"

# echo "--- Validating nginx_public.conf ---"

# docker run --rm \
#     -v $SCRIPT_DIR/config/public/nginx_public.conf:/etc/nginx/conf.d/default.conf \
#     -v $SCRIPT_DIR/config/includes:/etc/nginx/includes \
#    nginx bash -c 'mkdir -p /etc/letsencrypt/live/default && cd /etc/letsencrypt/live/default && touch fullchain.pem privkey.pem chain.pem && nginx -t'

# if [ $? -ne 0 ]; then
#     echo "nginx_public.conf configuration is invalid"
#     exit 1
# fi

# echo ""
# echo "--- Validating nginx_internal.conf ---"

# docker run --rm \
#     -v $SCRIPT_DIR/config/internal/nginx_internal.conf:/etc/nginx/conf.d/default.conf \
#     -v $SCRIPT_DIR/config/includes:/etc/nginx/includes \
#     nginx bash -c 'mkdir -p /etc/letsencrypt/live/default && cd /etc/letsencrypt/live/default && touch fullchain.pem privkey.pem chain.pem && nginx -t'

# if [ $? -ne 0 ]; then
#     echo "nginx_internal.conf configuration is invalid"
#     exit 1
# fi
