import type { Schema, Struct } from '@strapi/strapi';

export interface SharedHome extends Struct.ComponentSchema {
  collectionName: 'components_shared_homes';
  info: {
    displayName: 'home';
  };
  attributes: {
    description: Schema.Attribute.JSON &
      Schema.Attribute.CustomField<
        'plugin::better-blocks.better-blocks',
        {
          customColorsPresets: 'Black:#000000\nWhite:#FFFFFF\nGray:#808080\nRed:#FF0000\nBlue:#0000FF\nGreen:#008000\nYellow:#FFC107\nOrange:#FF7A00\nPurple:#8B5CF6\nPink:#EC4899';
          detailsStyle: 'github';
          disableDefaultColors: true;
        }
      >;
    image: Schema.Attribute.Media<'images' | 'files' | 'videos' | 'audios'>;
    image_position: Schema.Attribute.Enumeration<['left', 'right']>;
    title: Schema.Attribute.String;
  };
}

export interface SharedTeamDev extends Struct.ComponentSchema {
  collectionName: 'components_shared_team_devs';
  info: {
    displayName: 'team dev';
  };
  attributes: {
    description: Schema.Attribute.JSON &
      Schema.Attribute.CustomField<
        'plugin::better-blocks.better-blocks',
        {
          customColorsPresets: 'Black:#000000\nWhite:#FFFFFF\nGray:#808080\nRed:#FF0000\nBlue:#0000FF\nGreen:#008000\nYellow:#FFC107\nOrange:#FF7A00\nPurple:#8B5CF6\nPink:#EC4899';
          detailsStyle: 'github';
          disableDefaultColors: true;
        }
      >;
    image: Schema.Attribute.Media<'images' | 'files' | 'videos' | 'audios'>;
  };
}

declare module '@strapi/strapi' {
  export namespace Public {
    export interface ComponentSchemas {
      'shared.home': SharedHome;
      'shared.team-dev': SharedTeamDev;
    }
  }
}
