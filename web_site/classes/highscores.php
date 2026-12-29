<?php
if(!defined('INITIALIZED'))
	exit;

class Highscores extends DatabaseList
{
	const SKILL_FIST = 'fist';
	const SKILL_CLUB = 'club';
	const SKILL_SWORD = 'sword';
	const SKILL_AXE = 'axe';
	const SKILL_DISTANCE = 'dist';
	const SKILL_SHIELD = 'shielding';
	const SKILL_FISHING = 'fishing';
	const SKILL__MAGLEVEL = 7;
	const SKILL__LEVEL = 8;

	public $highscoreConfig;
	public $skillType;
	public $vocation = '';

	public function __construct($type, $limit = 5, $page = 0, $vocation = '')
	{
		$this->highscoreConfig = Website::getWebsiteConfig();
		parent::__construct();
		$this->skillType = $type;
		$this->setLimit($limit);
		$this->setOffset($page * $limit);
		$this->vocation = $vocation;
		switch($type)
		{
			case self::SKILL_FIST;
			case self::SKILL_CLUB;
			case self::SKILL_SWORD;
			case self::SKILL_AXE;
			case self::SKILL_DISTANCE;
			case self::SKILL_SHIELD;
			case self::SKILL_FISHING;
				$this->loadSkill();
				break;
			case self::SKILL__MAGLEVEL;
				$this->loadMagic();
				break;
			case self::SKILL__LEVEL;
				$this->loadLevel();
				break;
			default;
				new Error_Critic('', __METHOD__ . '(), unknown type: ' . htmlspecialchars($type));
				break;
		}
	}

	/**
	 * Build shared highscore filter excluding deleted, sample, and staff characters.
	 */
	private function buildBaseFilter()
	{
		$sampleAccountName = getenv('SAMPLE_ACCOUNT_NAME');
		if($sampleAccountName === false || $sampleAccountName === '')
			$sampleAccountName = 'otserver_templates';

		$filter = new SQL_Filter(new SQL_Field('account_id', 'players'), SQL_Filter::EQUAL, new SQL_Field('id', 'accounts'));
		$filter = new SQL_Filter($filter, SQL_Filter::CRITERIUM_AND, new SQL_Filter(new SQL_Field('deleted', 'players'), SQL_Filter::EQUAL, 0));
		$filter = new SQL_Filter($filter, SQL_Filter::CRITERIUM_AND, new SQL_Filter(new SQL_Field('name', 'accounts'), SQL_Filter::NOT_EQUAL, $sampleAccountName));
		$filter = new SQL_Filter($filter, SQL_Filter::CRITERIUM_AND, new SQL_Filter(new SQL_Field('name', 'players'), SQL_Filter::NOT_LIKE, '%Sample%'));

		$filter = new SQL_Filter($filter, SQL_Filter::CRITERIUM_AND, new SQL_Filter(new SQL_Field('vocation', 'players'), SQL_Filter::NOT_EQUAL, 24));

		if($this->vocation != '')
			$filter = new SQL_Filter($filter, SQL_Filter::CRITERIUM_AND, new SQL_Filter(new SQL_Field('vocation', 'players'), SQL_Filter::EQUAL, $this->vocation));

		if($this->highscoreConfig->isSetKey('groups_hidden'))
			foreach($this->highscoreConfig->getValue('groups_hidden') as $_group_filter)
				$filter = new SQL_Filter($filter, SQL_Filter::CRITERIUM_AND, new SQL_Filter(new SQL_Field('group_id', 'players'), SQL_Filter::NOT_EQUAL, $_group_filter));

		if($this->highscoreConfig->isSetKey('accounts_hidden'))
			foreach($this->highscoreConfig->getValue('accounts_hidden') as $_account_filter)
				$filter = new SQL_Filter($filter, SQL_Filter::CRITERIUM_AND, new SQL_Filter(new SQL_Field('account_id', 'players'), SQL_Filter::NOT_EQUAL, $_account_filter));

		return $filter;
	}

	public function loadSkill()
	{
		$this->setClass('Highscore');
		$this->addOrder(new SQL_Order(new SQL_Field('skill_' . $this->skillType), SQL_Order::DESC));
		$this->addOrder(new SQL_Order(new SQL_Field('skill_' . $this->skillType . '_tries'), SQL_Order::DESC));
		$this->addExtraField(new SQL_Field('flag', 'accounts'));
		$this->addExtraField(new SQL_Field('skill_' . $this->skillType, 'players', 'value'));
		$this->setFilter($this->buildBaseFilter());
	}

	public function loadMagic()
	{
		$this->setClass('Highscore');
		$this->addOrder(new SQL_Order(new SQL_Field('maglevel'), SQL_Order::DESC));
		$this->addOrder(new SQL_Order(new SQL_Field('manaspent'), SQL_Order::DESC));
		$this->addExtraField(new SQL_Field('flag', 'accounts'));
		$this->setFilter($this->buildBaseFilter());
	}

	public function loadLevel()
	{
		$this->setClass('Highscore');
		$this->addOrder(new SQL_Order(new SQL_Field('experience'), SQL_Order::DESC));
		$this->addExtraField(new SQL_Field('flag', 'accounts'));
		$this->setFilter($this->buildBaseFilter());
	}
}
