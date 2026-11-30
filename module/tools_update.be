import string
import tools_logger
import tools_web

var logger = tools_logger.logger

def update_tapp(name, url, path_module)
    #- Restart the device only after the download succeeds. -#
    logger.info(f'Starting {name} update from "{url}"')
    if !tools_web.download_url(url, path_module, nil)
        logger.error(f'Download of {name} failed')
        return false
    end
    logger.info(f'Downloaded {name} to "{path_module}". Restarting...')
    tasmota.cmd('Restart 1')
    return true
end

def get_latest_release_tag_github(org, repo)
    #- Preserve the exact release tag, including case, for asset URLs. -#
    var url = tools_web.resolve_redirects(f'https://github.com/{org}/{repo}/releases/latest')
    return string.split(url, '/').pop()
end

def get_latest_version_github(org, repo)
    #- Strip only the optional leading version marker. -#
    var tag = get_latest_release_tag_github(org, repo)
    if string.startswith(tag, 'v') || string.startswith(tag, 'V')
        return tag[1..]
    end
    return tag
end

def update_tapp_github_asset(url, org, repo, asset_filename, path_module)
    #- Accept an HTTP(S) URL, a version, or nil for the exact latest release tag. -#
    if path_module == nil
        path_module = f'/{asset_filename}'
    end
    if url != nil && (string.startswith(url, 'https://') || string.startswith(url, 'http://'))
        return update_tapp(repo, url, path_module)
    end
    var tag = url
    if tag == nil
        tag = get_latest_release_tag_github(org, repo)
    elif !string.startswith(tag, 'v') && !string.startswith(tag, 'V')
        tag = f'v{tag}'
    end
    url = f'https://github.com/{org}/{repo}/releases/download/{tag}/{asset_filename}'
    return update_tapp(repo, url, path_module)
end

var mod = module('tools_update')
mod.update_tapp = update_tapp
mod.get_latest_version_github = get_latest_version_github
mod.get_latest_release_tag_github = get_latest_release_tag_github
mod.update_tapp_github_asset = update_tapp_github_asset
return mod
