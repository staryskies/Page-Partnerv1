<?php
// This is a fictional initial staging fixture. No production content is copied.
function ff_block($html) { return "<!-- wp:paragraph -->\n<p>" . $html . "</p>\n<!-- /wp:paragraph -->"; }
function ff_page($title,$slug,$content) {
    $id = wp_insert_post(array('post_title'=>$title,'post_name'=>$slug,'post_type'=>'page','post_status'=>'publish','post_content'=>$content),true);
    if (is_wp_error($id)) { throw new Exception('Fixture page could not be created.'); }
    return $id;
}
$home=ff_page('Fieldwork Kitchens — fictional test business','home',ff_block('This is a fictional remodeling company used solely for Forefront integration testing. It does not sell services.')."\n".ff_block('Explore our <a href="/services/">services</a> and <a href="/projects/">project notes</a>.'));
ff_page('Services','services',ff_block('Fieldwork Kitchens is a fictional test business in San Jose, California. Its sample services include kitchen remodeling and cabinet installation.')."\n".ff_block('Read our <a href="/projects/">Willow Glen project</a>.'));
ff_page('Project notes','projects',ff_block('Willow Glen sample project: the team retained the original cabinet boxes and replaced the cabinet doors and drawer fronts in a fictional San Jose kitchen.')."\n".ff_block('This demonstration project is not a real customer or real business.'));
update_option('show_on_front','page');update_option('page_on_front',$home);
$editor=wp_create_user('forefront_editor',wp_generate_password(40,true,true),'forefront-editor@example.invalid');
if(is_wp_error($editor)){throw new Exception('Cannot create restricted test user.');}
(new WP_User($editor))->set_role('editor');
// Generate a normal WordPress application-password record and provision its
// high-entropy value from the server secret so the connector can authenticate.
$app=WP_Application_Passwords::create_new_application_password($editor,array('name'=>'Forefront private staging'));
if(is_wp_error($app)){throw new Exception('Cannot provision staging application password.');}
$secret=getenv('FF_WP_APP_PASSWORD');
if(!preg_match('/^[A-Za-z0-9]{24}$/D',$secret)){throw new Exception('Invalid staging credential format.');}
$records=WP_Application_Passwords::get_user_application_passwords($editor);
foreach($records as &$record){if($record['uuid']===$app[1]['uuid']){$record['password']=wp_fast_hash($secret);}}
unset($record);
update_user_meta($editor,WP_Application_Passwords::USERMETA_KEY_APPLICATION_PASSWORDS,$records);
unset($secret,$app,$records);
