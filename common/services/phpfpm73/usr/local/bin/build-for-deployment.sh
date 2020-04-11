#!/bin/bash

# Always run commands as www-data user
function run() {

    if [ $(whoami) != 'www-data' ]; then
        cmd="su - www-data -s /bin/bash -c "
    else
        cmd="/bin/bash -c "
    fi

    $cmd "cd $(pwd); $1"

}

# Set up any git submodules
run "git submodule init"
run "git submodule update"

# Set up Composer
run "composer install --no-progress"

# Install Node modules and compile assets (if needed)
if [ -f package.json ]; then
    echo "Installing Node modules..."
    run "yarn install --no-progress"
    echo "Compiling assets..."
    run "yarn prod --no-progress"
    echo "Done."
fi

