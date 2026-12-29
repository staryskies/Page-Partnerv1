<?php
/**
 * Plugin Name: Forefront disposable test read-only guard
 * Description: Do not permit REST mutations on this fixture.
 */
add_filter('rest_pre_dispatch', function($result,$server,$request){
    if(!in_array($request->get_method(),array('GET','HEAD','OPTIONS'),true)){
        return new WP_Error('forefront_read_only','This disposable WordPress fixture is read-only via REST.',array('status'=>403));
    }
    return $result;
},10,3);
